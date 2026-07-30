import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/cargo_listing_model.dart';

/// A driver's own upcoming-deliveries chain ("Sizning marshrutingiz") —
/// sourced from their already-accepted/in-transit listings, not a new
/// backend concept.
class RouteTimelineCard extends StatelessWidget {
  final List<CargoListingModel> deliveries;

  const RouteTimelineCard({super.key, required this.deliveries});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: scheme.outline.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.myRouteTitle, style: textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          for (int i = 0; i < deliveries.length; i++)
            _TimelineStop(
              label: i == 0 ? deliveries[i].pickup.label : deliveries[i].dropoff.label,
              isFirst: i == 0,
              isLast: i == deliveries.length - 1,
            ),
        ],
      ),
    );
  }
}

class _TimelineStop extends StatelessWidget {
  final String label;
  final bool isFirst;
  final bool isLast;

  const _TimelineStop({required this.label, required this.isFirst, required this.isLast});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isFirst ? AppColors.primaryBlue : Colors.transparent,
                border: Border.all(color: AppColors.primaryBlue, width: 2),
              ),
            ),
            if (!isLast)
              Container(width: 2, height: 28, color: AppColors.primaryBlue.withValues(alpha: 0.3)),
          ],
        ),
        const SizedBox(width: AppSpacing.sm),
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    );
  }
}
