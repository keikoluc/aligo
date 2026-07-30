import 'package:flutter/material.dart';

import '../../core/network/api_exception.dart';
import '../../core/network/profile_api.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/user_model.dart';
import 'availability_sheet.dart';
import 'pressable_scale.dart';
import 'pulsing_online_dot.dart';

/// Driver-only "ready for work" toggle — going online opens
/// [showAvailabilitySheet] to declare a destination + departure time,
/// which is what powers a shipper's "nearby drivers" section on their own
/// Home dashboard.
class AvailabilityToggleCard extends StatefulWidget {
  final String token;
  final UserModel user;
  final VoidCallback onChanged;

  const AvailabilityToggleCard({
    super.key,
    required this.token,
    required this.user,
    required this.onChanged,
  });

  @override
  State<AvailabilityToggleCard> createState() => _AvailabilityToggleCardState();
}

class _AvailabilityToggleCardState extends State<AvailabilityToggleCard> {
  final _profileApi = ProfileApi();
  bool _isBusy = false;

  Future<void> _goOnline() async {
    final bool went = await showAvailabilitySheet(context: context, token: widget.token);
    if (went) widget.onChanged();
  }

  Future<void> _goOffline() async {
    setState(() => _isBusy = true);
    try {
      await _profileApi.setAvailability(token: widget.token, isAvailable: false);
      widget.onChanged();
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool isAvailable = widget.user.isAvailable;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return PressableScale(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isAvailable
              ? AppColors.primaryBlue.withValues(alpha: 0.08)
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(
            color: isAvailable ? AppColors.primaryBlue : scheme.outline.withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isAvailable ? l10n.availabilityOnlineTitle : l10n.availabilityOfflineTitle,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  if (isAvailable) ...[
                    const SizedBox(height: 4),
                    const PulsingOnlineDot(),
                    if (widget.user.availableDropoff != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          widget.user.availableDropoff!.label,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                  ],
                ],
              ),
            ),
            _isBusy
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Switch(
                    value: isAvailable,
                    activeTrackColor: AppColors.primaryBlue,
                    onChanged: (value) => value ? _goOnline() : _goOffline(),
                  ),
          ],
        ),
      ),
    );
  }
}
