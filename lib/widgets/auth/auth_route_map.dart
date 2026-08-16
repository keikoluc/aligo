import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// A small, static route visual — a dashed line between a pickup and a
/// dropoff marker — used as [AuthSidePanel]'s content on the Login
/// screen. Deliberately restrained (no animation, no truck illustration)
/// to read as "logistics control system," not a cartoon map. Colors come
/// from the active [ColorScheme] (not hardcoded dark-navy/white) so it
/// reads correctly in both light and dark mode, matching the rest of
/// the app.
class AuthRouteMap extends StatelessWidget {
  final String headline;
  final String subtext;

  const AuthRouteMap({
    super.key,
    required this.headline,
    required this.subtext,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 160,
          child: CustomPaint(
            painter: _RoutePainter(
              routeColor: scheme.secondary,
              pickupColor: scheme.onSurfaceVariant,
            ),
            child: const SizedBox.expand(),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          headline,
          style: textTheme.headlineMedium?.copyWith(color: scheme.onSurface),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          subtext,
          style: textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _RoutePainter extends CustomPainter {
  final Color routeColor;
  final Color pickupColor;

  _RoutePainter({required this.routeColor, required this.pickupColor});

  @override
  void paint(Canvas canvas, Size size) {
    final Offset pickup = Offset(size.width * 0.08, size.height * 0.85);
    final Offset dropoff = Offset(size.width * 0.92, size.height * 0.15);
    final Offset control = Offset(size.width * 0.55, size.height * 0.05);

    final Path route = Path()
      ..moveTo(pickup.dx, pickup.dy)
      ..quadraticBezierTo(control.dx, control.dy, dropoff.dx, dropoff.dy);

    final Paint routePaint = Paint()
      ..color = routeColor.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(_dashPath(route, dashLength: 6, gapLength: 6), routePaint);

    _drawMarker(canvas, pickup, pickupColor);
    _drawMarker(canvas, dropoff, routeColor);
  }

  void _drawMarker(Canvas canvas, Offset center, Color color) {
    canvas.drawCircle(
      center,
      8,
      Paint()..color = color.withValues(alpha: 0.18),
    );
    canvas.drawCircle(center, 4, Paint()..color = color);
  }

  Path _dashPath(
    Path source, {
    required double dashLength,
    required double gapLength,
  }) {
    final Path dashed = Path();
    for (final PathMetric metric in source.computeMetrics()) {
      double distance = 0;
      bool draw = true;
      while (distance < metric.length) {
        final double next = distance + (draw ? dashLength : gapLength);
        if (draw) {
          dashed.addPath(
            metric.extractPath(distance, next.clamp(0, metric.length)),
            Offset.zero,
          );
        }
        distance = next;
        draw = !draw;
      }
    }
    return dashed;
  }

  @override
  bool shouldRepaint(covariant _RoutePainter oldDelegate) =>
      oldDelegate.routeColor != routeColor ||
      oldDelegate.pickupColor != pickupColor;
}
