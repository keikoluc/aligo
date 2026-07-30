import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/dashboard_model.dart';

/// Summary card for a route's recent activity ("Yo'nalishlar statistikasi").
class TrendingRouteCard extends StatelessWidget {
  final TrendingRouteModel route;

  const TrendingRouteCard({super.key, required this.route});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Container(
      width: 200,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: scheme.outline.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_fire_department, size: 16, color: AppColors.amber),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '${route.pickupLabel} → ${route.dropoffLabel}',
                  style: textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.cargoCountValue(route.cargoCount), style: textTheme.bodySmall),
          Text(l10n.driverCountValue(route.driverCount), style: textTheme.bodySmall),
          const SizedBox(height: 4),
          Text(l10n.avgPriceLabel, style: textTheme.bodySmall),
          Text(
            route.avgPrice != null
                ? l10n.priceValue(route.avgPrice!.round().toString())
                : '—',
            style: textTheme.titleSmall?.copyWith(color: AppColors.primaryBlue),
          ),
        ],
      ),
    );
  }
}
