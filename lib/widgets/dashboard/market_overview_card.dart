import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/dashboard_model.dart';

/// "Today's Market" stat grid — every number here comes straight out of
/// the already-fetched [DashboardHomeModel], just presented as a single
/// glanceable widget instead of scattered across sections.
class MarketOverviewCard extends StatelessWidget {
  final int activeCargoCount;
  final int activeDriverCount;
  final PriceAnalyticsModel? priceAnalytics;
  final TrendingRouteModel? topRoute;

  const MarketOverviewCard({
    super.key,
    required this.activeCargoCount,
    required this.activeDriverCount,
    this.priceAnalytics,
    this.topRoute,
  });

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [AppColors.primaryBlueDark.withValues(alpha: 0.35), AppColors.slate]
              : [AppColors.primaryBlueLight, AppColors.white],
        ),
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.marketOverviewTitle, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _Metric(
                  icon: Icons.inventory_2_outlined,
                  label: l10n.activeCargoLabel,
                  value: activeCargoCount.toString(),
                ),
              ),
              Expanded(
                child: _Metric(
                  icon: Icons.local_shipping_outlined,
                  label: l10n.activeDriversLabel,
                  value: activeDriverCount.toString(),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _Metric(
                  icon: Icons.payments_outlined,
                  label: l10n.avgPriceLabel,
                  value: priceAnalytics?.avgPrice != null
                      ? l10n.priceValue(priceAnalytics!.avgPrice!.round().toString())
                      : '—',
                ),
              ),
              Expanded(
                child: _Metric(
                  icon: Icons.local_fire_department_outlined,
                  label: l10n.mostPopularRouteLabel,
                  value: topRoute != null
                      ? '${topRoute!.pickupLabel} → ${topRoute!.dropoffLabel}'
                      : '—',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _Metric({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.primaryBlue),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodySmall),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
