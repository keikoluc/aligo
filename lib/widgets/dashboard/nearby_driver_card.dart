import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/format/dashboard_scoring.dart';
import '../../core/format/eta_estimator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/dashboard_model.dart';
import 'ai_match_badge.dart';
import 'pressable_scale.dart';
import 'pulsing_online_dot.dart';

/// Premium "journey card" for a driver currently advertising themselves as
/// available, shown on a shipper's Home dashboard. Shows a single-leg
/// "near you → declared destination" route — the API only returns one
/// declared destination per driver, so this doesn't fabricate a
/// multi-stop chain.
class NearbyDriverCard extends StatelessWidget {
  final NearbyDriverModel driver;

  const NearbyDriverCard({super.key, required this.driver});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String initial = (driver.fullName?.trim().isNotEmpty ?? false)
        ? driver.fullName!.trim()[0].toUpperCase()
        : '?';
    final Duration eta = estimateTravelTime(driver.distanceKm);
    final int match = aiMatchPercent(
      distanceKm: driver.distanceKm,
      ratingAvg: driver.ratingAvg,
      recommended: driver.recommended,
    );

    return PressableScale(
      child: Container(
        width: 260,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: scheme.outline.withValues(alpha: 0.5)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.primaryBlueLight,
                  child: Text(
                    initial,
                    style: const TextStyle(color: AppColors.primaryBlueDark, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              driver.fullName ?? l10n.aligoCargo,
                              style: textTheme.titleSmall,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.verified, size: 14, color: AppColors.primaryBlue),
                        ],
                      ),
                      const PulsingOnlineDot(),
                    ],
                  ),
                ),
                if (driver.recommended) AiMatchBadge(percent: match, compact: true),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            _RouteLine(destinationLabel: driver.dropoff?.label, l10n: l10n),
            const SizedBox(height: AppSpacing.sm),
            Text(driver.vehicle.brandModel, style: textTheme.bodyMedium),
            if (driver.ratingAvg != null)
              Row(
                children: [
                  const Icon(Icons.star, size: 14, color: AppColors.amber),
                  const SizedBox(width: 2),
                  Text(
                    '${driver.ratingAvg!.toStringAsFixed(1)} · ${l10n.reviewsCountValue(driver.ratingCount)}',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                if (driver.vehicle.capacityTons != null)
                  Expanded(
                    child: _Stat(
                      label: l10n.availableCapacityLabel,
                      value: l10n.tonsValue(driver.vehicle.capacityTons!.toStringAsFixed(1)),
                    ),
                  ),
                Expanded(
                  child: _Stat(
                    label: l10n.distanceLabel,
                    value: l10n.kmValue(driver.distanceKm.toStringAsFixed(1)),
                  ),
                ),
                Expanded(
                  child: _Stat(label: l10n.etaLabel, value: _etaText(l10n, eta)),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(40),
                ),
                onPressed: driver.phone == null
                    ? null
                    : () => launchUrl(Uri.parse('tel:${driver.phone}')),
                child: Text(l10n.contactButton),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _etaText(AppLocalizations l10n, Duration eta) {
    final int hours = eta.inHours;
    final int minutes = eta.inMinutes.remainder(60);
    return hours > 0 ? l10n.etaHoursMinutesValue(hours, minutes) : l10n.etaMinutesOnlyValue(minutes);
  }
}

class _RouteLine extends StatelessWidget {
  final String? destinationLabel;
  final AppLocalizations l10n;

  const _RouteLine({required this.destinationLabel, required this.l10n});

  @override
  Widget build(BuildContext context) {
    if (destinationLabel == null) return const SizedBox.shrink();
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        const Icon(Icons.my_location, size: 12, color: AppColors.primaryBlue),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Container(height: 2, color: AppColors.primaryBlue.withValues(alpha: 0.25)),
          ),
        ),
        const Icon(Icons.location_on, size: 14, color: AppColors.primaryBlue),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            destinationLabel!,
            style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;

  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(value, style: Theme.of(context).textTheme.titleSmall),
      ],
    );
  }
}
