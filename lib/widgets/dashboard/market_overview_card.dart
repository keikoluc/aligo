import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/dashboard_model.dart';

/// "Bugungi bozor" (Today's Market) stat grid — every number here comes
/// straight out of the already-fetched [DashboardHomeModel], laid out as
/// vibrant individual stat cards instead of plain label/value rows so it
/// reads at a glance on both phone and desktop widths.
class MarketOverviewCard extends StatelessWidget {
  final int activeCargoCount;
  final int activeDriverCount;

  /// Average price across the active/nearby cargo actually shown on this
  /// dashboard — deliberately not [PriceAnalyticsModel.avgPrice], which is
  /// scoped to a single route and would misrepresent "the market" here.
  final double? avgPrice;
  final TrendingRouteModel? topRoute;

  const MarketOverviewCard({
    super.key,
    required this.activeCargoCount,
    required this.activeDriverCount,
    this.avgPrice,
    this.topRoute,
  });

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    final cards = [
      _StatCardData(
        icon: Icons.inventory_2_rounded,
        label: l10n.activeCargoLabel,
        value: activeCargoCount.toString(),
        color: AppColors.primaryBlue,
      ),
      _StatCardData(
        icon: Icons.local_shipping_rounded,
        label: l10n.activeDriversLabel,
        value: activeDriverCount.toString(),
        color: AppColors.success,
      ),
      _StatCardData(
        icon: Icons.payments_rounded,
        label: l10n.avgPriceLabel,
        value: avgPrice != null ? l10n.priceValue(avgPrice!.round().toString()) : '—',
        color: AppColors.amberDark,
      ),
      _StatCardData(
        icon: Icons.local_fire_department_rounded,
        label: l10n.mostPopularRouteLabel,
        value: topRoute != null ? '${topRoute!.pickupLabel} → ${topRoute!.dropoffLabel}' : '—',
        color: AppColors.violet,
        isRoute: true,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWide = constraints.maxWidth >= AppBreakpoints.web;
        final int columns = isWide ? 4 : 2;
        final double gap = AppSpacing.sm;
        final double cardWidth = (constraints.maxWidth - gap * (columns - 1)) / columns;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Text(l10n.marketOverviewTitle, style: Theme.of(context).textTheme.titleMedium),
            ),
            Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final card in cards) SizedBox(width: cardWidth, child: _StatCard(data: card)),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _StatCardData {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final bool isRoute;

  const _StatCardData({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.isRoute = false,
  });
}

class _StatCard extends StatefulWidget {
  final _StatCardData data;

  const _StatCard({required this.data});

  @override
  State<_StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<_StatCard> {
  bool _hovering = false;

  int? get _numericValue => int.tryParse(widget.data.value);

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color color = widget.data.color;
    final int? numeric = _numericValue;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        offset: _hovering ? const Offset(0, -0.03) : Offset.zero,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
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
            border: Border.all(color: color.withValues(alpha: _hovering ? 0.35 : 0.16)),
            boxShadow: _hovering ? AppShadows.glow(color) : AppShadows.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(AppRadius.md)),
                child: Icon(widget.data.icon, size: 18, color: Colors.white),
              ),
              const SizedBox(height: AppSpacing.sm),
              numeric != null
                  ? TweenAnimationBuilder<int>(
                      tween: IntTween(begin: 0, end: numeric),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.easeOutCubic,
                      builder: (context, count, _) => Text(
                        '$count',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    )
                  : Text(
                      widget.data.value,
                      style: widget.data.isRoute
                          ? Theme.of(context).textTheme.titleSmall
                          : Theme.of(context).textTheme.headlineMedium,
                      maxLines: widget.data.isRoute ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                    ),
              const SizedBox(height: 2),
              Text(
                widget.data.label,
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
