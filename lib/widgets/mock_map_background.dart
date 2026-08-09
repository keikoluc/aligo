import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/config/app_config.dart';
import '../core/theme/app_colors.dart';
import '../models/cargo_listing_model.dart';

/// Real-map fallback for platforms the Mapbox Maps SDK doesn't ship
/// native bindings for (web, desktop — see [AligoMapView.isSupported]).
///
/// Renders an actual Mapbox Static Images API snapshot — a plain HTTPS
/// PNG, so it works anywhere `Image.network` does, no maps SDK required —
/// framed around [pickup]/[dropoff] with matching pins, sized to the
/// widget's actual on-screen bounds. [driverPosition] (its real lat/lng,
/// not a pre-normalized offset — see [_Bounds.normalize]) is drawn as a
/// small dot on top, positioned within the exact same bounding box the
/// image itself was requested with, so it doesn't require re-fetching the
/// image to move and — unlike before this used an explicit bbox — actually
/// lines up with the map underneath instead of floating at an
/// approximate spot Mapbox's own "auto" pin-fitting didn't expose.
class MockMapBackground extends StatelessWidget {
  static const GeoPoint _defaultPickup = GeoPoint(
    label: '',
    lat: 41.3486,
    lng: 69.2925,
  );
  static const GeoPoint _defaultDropoff = GeoPoint(
    label: '',
    lat: 41.3264,
    lng: 69.2360,
  );

  final GeoPoint? pickup;
  final GeoPoint? dropoff;
  final GeoPoint? driverPosition;

  const MockMapBackground({
    super.key,
    this.pickup,
    this.dropoff,
    this.driverPosition,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final GeoPoint from = pickup ?? _defaultPickup;
    final GeoPoint to = dropoff ?? _defaultDropoff;

    return Container(
      color: isDark ? const Color(0xFF10192B) : const Color(0xFFE8EDF3),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // The Static Images API caps each side at 1280 (pre-@2x) —
          // clamp so a wide desktop/web window doesn't request past that.
          final int width = constraints.maxWidth.isFinite
              ? constraints.maxWidth.clamp(120, 1280).round()
              : 400;
          final int height = constraints.maxHeight.isFinite
              ? constraints.maxHeight.clamp(120, 1280).round()
              : 400;
          final bool retina = MediaQuery.of(context).devicePixelRatio > 1;
          final _Bounds bounds = _Bounds.around(from, to, width: width, height: height);
          final String url = bounds.staticMapUrl(
            isDark: isDark,
            width: width,
            height: height,
            retina: retina,
            from: from,
            to: to,
          );

          return Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                url,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) =>
                    progress == null ? child : const SizedBox.shrink(),
                errorBuilder: (context, error, stack) =>
                    const SizedBox.shrink(),
              ),
              if (driverPosition != null)
                Align(
                  alignment: _toAlignment(bounds.normalize(driverPosition!)),
                  child: const _DriverDot(),
                ),
            ],
          );
        },
      ),
    );
  }

  Alignment _toAlignment(Offset normalized) =>
      Alignment(normalized.dx * 2 - 1, normalized.dy * 2 - 1);
}

/// A padded geographic bounding box around a pickup/dropoff pair,
/// pre-stretched to match the requested image's aspect ratio.
///
/// The Static Images API's `[minLng,minLat,maxLng,maxLat]` bbox mode
/// always preserves the bbox's own aspect ratio when fitting it into
/// `WIDTHxHEIGHT`, expanding whichever axis has slack — so a bbox with
/// a *different* ratio than the requested image ends up covering more
/// ground on one axis than we asked for, silently invalidating any
/// lat/lng-to-pixel math done against the original box. Matching the
/// ratio up front means the image Mapbox renders covers exactly this
/// box, so [normalize] lines up with it pixel-for-pixel.
class _Bounds {
  final double minLat;
  final double maxLat;
  final double minLng;
  final double maxLng;

  const _Bounds({
    required this.minLat,
    required this.maxLat,
    required this.minLng,
    required this.maxLng,
  });

  factory _Bounds.around(
    GeoPoint a,
    GeoPoint b, {
    required int width,
    required int height,
  }) {
    double minLat = math.min(a.lat, b.lat);
    double maxLat = math.max(a.lat, b.lat);
    double minLng = math.min(a.lng, b.lng);
    double maxLng = math.max(a.lng, b.lng);

    // A same-point (or near-identical) pickup/dropoff would otherwise
    // collapse to a zero-size box with no sensible zoom level.
    const double minSpanDeg = 0.01;
    if (maxLat - minLat < minSpanDeg) {
      final double mid = (minLat + maxLat) / 2;
      minLat = mid - minSpanDeg / 2;
      maxLat = mid + minSpanDeg / 2;
    }
    if (maxLng - minLng < minSpanDeg) {
      final double mid = (minLng + maxLng) / 2;
      minLng = mid - minSpanDeg / 2;
      maxLng = mid + minSpanDeg / 2;
    }

    // 25% breathing room so the pins (and the driver dot) don't sit
    // flush against the image edge.
    const double paddingFraction = 0.25;
    final double latPad = (maxLat - minLat) * paddingFraction;
    final double lngPad = (maxLng - minLng) * paddingFraction;
    minLat -= latPad;
    maxLat += latPad;
    minLng -= lngPad;
    maxLng += lngPad;

    // A degree of longitude covers less ground than a degree of
    // latitude away from the equator (by cos(latitude)) — correct for
    // that before comparing spans, or this over/under-stretches east-west.
    final double latRad = ((minLat + maxLat) / 2) * math.pi / 180;
    final double lngScale = math.cos(latRad).clamp(0.1, 1.0);
    final double targetRatio = width / height;
    final double currentRatio = ((maxLng - minLng) * lngScale) / (maxLat - minLat);

    if (currentRatio < targetRatio) {
      // Box is too tall for the image — widen it east/west.
      final double targetLngSpan = (maxLat - minLat) * targetRatio / lngScale;
      final double extra = (targetLngSpan - (maxLng - minLng)) / 2;
      minLng -= extra;
      maxLng += extra;
    } else if (currentRatio > targetRatio) {
      // Box is too wide — extend it north/south.
      final double targetLatSpan = (maxLng - minLng) * lngScale / targetRatio;
      final double extra = (targetLatSpan - (maxLat - minLat)) / 2;
      minLat -= extra;
      maxLat += extra;
    }

    return _Bounds(minLat: minLat, maxLat: maxLat, minLng: minLng, maxLng: maxLng);
  }

  /// Normalized (0..1) position of [point] within these bounds — dx=0/1
  /// is the west/east edge, dy=0/1 is the north/south edge, matching how
  /// [Alignment] and the Static Images API's own top-left origin read.
  Offset normalize(GeoPoint point) {
    final double dx = ((point.lng - minLng) / (maxLng - minLng)).clamp(0.0, 1.0);
    final double dy = (1 - (point.lat - minLat) / (maxLat - minLat)).clamp(0.0, 1.0);
    return Offset(dx, dy);
  }

  String staticMapUrl({
    required bool isDark,
    required int width,
    required int height,
    required bool retina,
    required GeoPoint from,
    required GeoPoint to,
  }) {
    final String style = isDark ? 'dark-v11' : 'streets-v12';
    final String pins =
        'pin-s+0f172a(${from.lng},${from.lat}),'
        'pin-s+f59e0b(${to.lng},${to.lat})';
    final String bbox =
        '[${minLng.toStringAsFixed(6)},${minLat.toStringAsFixed(6)},'
        '${maxLng.toStringAsFixed(6)},${maxLat.toStringAsFixed(6)}]';
    final String size = '${width}x$height${retina ? '@2x' : ''}';
    return 'https://api.mapbox.com/styles/v1/mapbox/$style/static/'
        '$pins/$bbox/$size'
        '?access_token=${AppConfig.mapboxAccessToken}';
  }
}

class _DriverDot extends StatelessWidget {
  const _DriverDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.info.withValues(alpha: 0.22),
      ),
      child: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.info,
          border: Border.all(color: Colors.white, width: 2),
        ),
      ),
    );
  }
}
