import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Base shimmer block: a looping gradient sweep over a rounded rect, the
/// building block every skeleton shape below is made of. Hand-rolled with
/// [AnimationController] rather than a package — no new dependency needed
/// for a single repeating gradient sweep.
class _ShimmerBox extends StatefulWidget {
  final double? width;
  final double height;
  final BorderRadius? borderRadius;

  const _ShimmerBox({
    this.width,
    required this.height,
    this.borderRadius,
  });

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color base = isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.05);
    final Color sheen = isDark ? Colors.white.withValues(alpha: 0.14) : Colors.black.withValues(alpha: 0.10);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final double t = _controller.value;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius ?? BorderRadius.circular(AppRadius.md),
            gradient: LinearGradient(
              begin: Alignment(-1 + 3 * t, 0),
              end: Alignment(0 + 3 * t, 0),
              colors: [base, sheen, base],
            ),
          ),
        );
      },
    );
  }
}

/// Skeleton shape matching the hero section while the dashboard loads.
class HeroSkeleton extends StatelessWidget {
  const HeroSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _ShimmerBox(width: 140, height: 16),
        const SizedBox(height: AppSpacing.sm),
        const _ShimmerBox(width: 220, height: 28),
        const SizedBox(height: AppSpacing.sm),
        const _ShimmerBox(width: double.infinity, height: 44),
      ],
    );
  }
}

/// A row of horizontally-scrolling card skeletons, matching the driver /
/// cargo / trending-route sections.
class HorizontalCardsSkeleton extends StatelessWidget {
  final double height;
  final double cardWidth;

  const HorizontalCardsSkeleton({super.key, this.height = 150, this.cardWidth = 220});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: 3,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, _) => _ShimmerBox(
          width: cardWidth,
          height: height,
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
      ),
    );
  }
}

/// Skeleton matching the price-analytics chart card.
class ChartCardSkeleton extends StatelessWidget {
  const ChartCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return _ShimmerBox(height: 210, borderRadius: BorderRadius.circular(AppRadius.xl));
  }
}

/// Skeleton matching the market-overview stat grid.
class MarketOverviewSkeleton extends StatelessWidget {
  const MarketOverviewSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return _ShimmerBox(height: 140, borderRadius: BorderRadius.circular(AppRadius.xl));
  }
}
