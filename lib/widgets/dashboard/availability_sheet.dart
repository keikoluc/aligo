import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../core/network/api_exception.dart';
import '../../core/network/profile_api.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/cargo_listing_model.dart';
import '../../screens/cargo/post_listing_screen.dart' show LocationPickerSheet;

/// Redesigned "go online" flow for a driver: origin status, destination,
/// departure time — all wired to the existing `PUT /api/profile/availability`
/// (unchanged). "Price" and "Additional notes" are shown per the mockup's
/// request but are presentational only (disabled, "coming soon") since
/// that endpoint has no such parameters and isn't being touched.
Future<bool> showAvailabilitySheet({
  required BuildContext context,
  required String token,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => AvailabilitySheet(token: token),
  );
  return result ?? false;
}

class AvailabilitySheet extends StatefulWidget {
  final String token;

  const AvailabilitySheet({super.key, required this.token});

  @override
  State<AvailabilitySheet> createState() => _AvailabilitySheetState();
}

enum _Step { locating, form, submitting, done }

class _AvailabilitySheetState extends State<AvailabilitySheet> {
  final _profileApi = ProfileApi();
  _Step _step = _Step.locating;
  Position? _position;
  GeoPoint? _dropoff;
  TimeOfDay? _departsAt;
  String? _error;

  @override
  void initState() {
    super.initState();
    _locate();
  }

  Future<void> _locate() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      if (mounted) {
        setState(() {
          _step = _Step.form;
          _error = AppLocalizations.of(context)!.locationPermissionRequired;
        });
      }
      return;
    }
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      if (!mounted) return;
      setState(() {
        _position = position;
        _step = _Step.form;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _step = _Step.form;
          _error = AppLocalizations.of(context)!.couldNotReachServer;
        });
      }
    }
  }

  Future<void> _pickDropoff() async {
    final GeoPoint? result = await showModalBottomSheet<GeoPoint>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const LocationPickerSheet(isPickup: false),
    );
    if (result != null && mounted) setState(() => _dropoff = result);
  }

  Future<void> _pickTime() async {
    final TimeOfDay? time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (time != null && mounted) setState(() => _departsAt = time);
  }

  Future<void> _submit() async {
    if (_position == null || _dropoff == null) return;
    setState(() {
      _step = _Step.submitting;
      _error = null;
    });
    final DateTime? departsAt = _departsAt == null
        ? null
        : DateTime(
            DateTime.now().year,
            DateTime.now().month,
            DateTime.now().day,
            _departsAt!.hour,
            _departsAt!.minute,
          );
    try {
      await _profileApi.setAvailability(
        token: widget.token,
        isAvailable: true,
        lat: _position!.latitude,
        lng: _position!.longitude,
        dropoff: _dropoff,
        departsAt: departsAt,
      );
      if (!mounted) return;
      setState(() => _step = _Step.done);
      await Future.delayed(const Duration(milliseconds: 700));
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _step = _Step.form;
          _error = e.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : AppColors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
          ),
          child: AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            child: _buildStep(context, l10n),
          ),
        ),
      ),
    );
  }

  Widget _buildStep(BuildContext context, AppLocalizations l10n) {
    switch (_step) {
      case _Step.locating:
        return const SizedBox(
          height: 160,
          child: Center(child: CircularProgressIndicator()),
        );
      case _Step.done:
        return SizedBox(
          height: 160,
          child: Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 350),
              curve: Curves.elasticOut,
              builder: (context, value, child) => Transform.scale(scale: value, child: child),
              child: const Icon(Icons.check_circle, color: AppColors.success, size: 64),
            ),
          ),
        );
      case _Step.form:
      case _Step.submitting:
        final bool busy = _step == _Step.submitting;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.availabilitySheetTitle, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            _FieldRow(
              icon: Icons.my_location,
              label: l10n.availabilityOriginLabel,
              value: _position != null ? l10n.availabilityOriginKnown : l10n.availabilityOriginUnknown,
              onTap: null,
            ),
            _FieldRow(
              icon: Icons.location_on_outlined,
              label: l10n.dropoffLocationLabel,
              value: _dropoff?.label ?? l10n.tapToSearchAddress,
              onTap: _pickDropoff,
            ),
            _FieldRow(
              icon: Icons.schedule,
              label: l10n.availabilityDepartsAtLabel,
              value: _departsAt?.format(context) ?? l10n.availabilityDepartsAtHint,
              onTap: _pickTime,
            ),
            _FieldRow(
              icon: Icons.payments_outlined,
              label: l10n.availabilityPriceLabel,
              value: l10n.comingSoonLabel,
              onTap: null,
              disabled: true,
            ),
            _FieldRow(
              icon: Icons.notes_outlined,
              label: l10n.availabilityNotesLabel,
              value: l10n.comingSoonLabel,
              onTap: null,
              disabled: true,
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                ),
                onPressed: (busy || _position == null || _dropoff == null) ? null : _submit,
                child: busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text(l10n.availabilityGoOnlineButton),
              ),
            ),
          ],
        );
    }
  }
}

class _FieldRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;
  final bool disabled;

  const _FieldRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = disabled
        ? Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.5)
        : Theme.of(context).colorScheme.onSurface;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.bodySmall),
                  Text(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: color)),
                ],
              ),
            ),
            if (onTap != null) const Icon(Icons.chevron_right, size: 18),
          ],
        ),
      ),
    );
  }
}
