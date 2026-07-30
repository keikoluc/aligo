import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/dashboard_model.dart';

/// Day-over-day/week-over-week change chip, computed from the weekly
/// trend points the API already returns (first vs. last non-null value)
/// — no backend "growth" field involved.
class _TrendChip extends StatelessWidget {
  final List<PricePoint> points;
  final AppLocalizations l10n;

  const _TrendChip({required this.points, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final double first = points.first.avgPrice!;
    final double last = points.last.avgPrice!;
    if (first == 0) return const SizedBox.shrink();
    final double changePercent = ((last - first) / first) * 100;
    final bool isUp = changePercent >= 0;
    final Color color = isUp ? AppColors.success : Theme.of(context).colorScheme.error;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isUp ? Icons.arrow_upward : Icons.arrow_downward, size: 12, color: color),
          const SizedBox(width: 2),
          Text(
            l10n.priceChangePercentValue(changePercent.abs().toStringAsFixed(0)),
            style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

/// Market price summary for a single route ("Narxlar qanday?"): a small
/// line chart plus lowest/average/highest.
class PriceAnalyticsCard extends StatelessWidget {
  final PriceAnalyticsModel analytics;

  const PriceAnalyticsCard({super.key, required this.analytics});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    final points = analytics.weeklyTrend
        .where((p) => p.avgPrice != null)
        .toList(growable: false);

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
          Row(
            children: [
              Expanded(
                child: Text(
                  '${analytics.pickupLabel} → ${analytics.dropoffLabel}',
                  style: textTheme.titleSmall,
                ),
              ),
              if (points.length >= 2) _TrendChip(points: points, l10n: l10n),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (points.length >= 2)
            SizedBox(
              height: 100,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  lineTouchData: const LineTouchData(enabled: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: [
                        for (int i = 0; i < points.length; i++)
                          FlSpot(i.toDouble(), points[i].avgPrice!),
                      ],
                      isCurved: true,
                      color: AppColors.primaryBlue,
                      barWidth: 3,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.primaryBlue.withValues(alpha: 0.22),
                            AppColors.primaryBlue.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _PriceStat(label: l10n.lowestPriceLabel, value: analytics.minPrice, l10n: l10n),
              ),
              Expanded(
                child: _PriceStat(
                  label: l10n.avgPriceLabel,
                  value: analytics.avgPrice,
                  l10n: l10n,
                  highlight: true,
                ),
              ),
              Expanded(
                child: _PriceStat(label: l10n.highestPriceLabel, value: analytics.maxPrice, l10n: l10n),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PriceStat extends StatelessWidget {
  final String label;
  final double? value;
  final AppLocalizations l10n;
  final bool highlight;

  const _PriceStat({
    required this.label,
    required this.value,
    required this.l10n,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(
          value != null ? l10n.priceValue(value!.round().toString()) : '—',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: highlight ? AppColors.primaryBlue : null,
          ),
        ),
      ],
    );
  }
}
