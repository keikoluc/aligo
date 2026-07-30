import 'package:flutter/material.dart';

import '../../core/geo/uzbekistan_cities.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/dashboard_model.dart';

/// A stylized mini map of Uzbekistan with glowing lines between routes'
/// pickup/dropoff cities, weighted by how much cargo is moving on each —
/// built entirely client-side from the hardcoded city lookup in
/// `core/geo/uzbekistan_cities.dart`, no backend geodata involved. Routes
/// whose labels don't match a known city are simply skipped here (they
/// still show up in the plain card list rendered alongside this).
class TrendingRoutesMap extends StatelessWidget {
  final List<TrendingRouteModel> routes;

  const TrendingRoutesMap({super.key, required this.routes});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final plottable = routes.where((r) => findCity(r.pickupLabel) != null && findCity(r.dropoffLabel) != null);

    if (plottable.isEmpty) return const SizedBox.shrink();

    final int maxCount = routes.map((r) => r.cargoCount).fold(1, (a, b) => a > b ? a : b);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 220,
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate : AppColors.offWhite,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _HeatMapPainter(routes: routes, maxCount: maxCount, isDark: isDark),
            ),
          ),
          Positioned(
            left: AppSpacing.sm,
            top: AppSpacing.sm,
            child: Text(
              l10n.trendingRoutesMapHint,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeatMapPainter extends CustomPainter {
  final List<TrendingRouteModel> routes;
  final int maxCount;
  final bool isDark;

  _HeatMapPainter({required this.routes, required this.maxCount, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final Set<String> plottedCities = {};

    for (final route in routes) {
      final origin = findCity(route.pickupLabel);
      final dest = findCity(route.dropoffLabel);
      if (origin == null || dest == null) continue;

      final o = projectFraction(origin.lat, origin.lng);
      final d = projectFraction(dest.lat, dest.lng);
      final Offset p1 = Offset(o.dx * size.width, o.dy * size.height);
      final Offset p2 = Offset(d.dx * size.width, d.dy * size.height);

      final double weight = (route.cargoCount / maxCount).clamp(0.15, 1.0);

      // Soft glow: a wide, blurred stroke under a thinner solid line.
      final glowPaint = Paint()
        ..color = AppColors.primaryBlue.withValues(alpha: 0.25 * weight)
        ..strokeWidth = 6 * weight
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawLine(p1, p2, glowPaint);

      final linePaint = Paint()
        ..color = AppColors.primaryBlue.withValues(alpha: 0.6 + 0.4 * weight)
        ..strokeWidth = 1.5 + 2 * weight
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(p1, p2, linePaint);

      plottedCities.add(route.pickupLabel);
      plottedCities.add(route.dropoffLabel);
    }

    for (final route in routes) {
      for (final label in [route.pickupLabel, route.dropoffLabel]) {
        if (!plottedCities.contains(label)) continue;
        final city = findCity(label);
        if (city == null) continue;
        final f = projectFraction(city.lat, city.lng);
        final Offset p = Offset(f.dx * size.width, f.dy * size.height);
        canvas.drawCircle(p, 4, Paint()..color = AppColors.primaryBlueDark);
        canvas.drawCircle(
          p,
          6,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HeatMapPainter oldDelegate) =>
      oldDelegate.routes != routes || oldDelegate.isDark != isDark;
}
