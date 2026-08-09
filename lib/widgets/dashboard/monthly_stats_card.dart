import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/dashboard_model.dart';

/// "Bu oy" (This month) personal summary — a driver's earnings from
/// deliveries they completed this calendar month, or a shipper's spend on
/// shipments that actually went through (see backend
/// dashboardService.getMonthlyStats). Deliberately separate from
/// [MarketOverviewCard], which is market-wide activity, not the current
/// user's own money.
class MonthlyStatsCard extends StatelessWidget {
  final MonthlyStatsModel stats;
  final bool isShipper;

  const MonthlyStatsCard({super.key, required this.stats, required this.isShipper});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color color = isShipper ? AppColors.primaryBlue : AppColors.success;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [color.withValues(alpha: 0.22), AppColors.slateLight]
              : [color.withValues(alpha: 0.12), AppColors.white],
        ),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: color.withValues(alpha: 0.16)),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.monthlyStatsTitle, style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _Stat(
                  label: isShipper ? l10n.monthlySpendingLabel : l10n.monthlyEarningsLabel,
                  value: l10n.priceValue(stats.total.round().toString()),
                  color: color,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _Stat(
                  label: isShipper
                      ? l10n.monthlyShipmentsCountLabel
                      : l10n.monthlyDeliveriesCountLabel,
                  value: stats.count.toString(),
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _Stat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: textTheme.headlineSmall?.copyWith(color: color, fontWeight: FontWeight.w800),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(label, style: textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
      ],
    );
  }
}
