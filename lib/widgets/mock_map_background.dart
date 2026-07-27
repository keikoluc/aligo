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
/// widget's actual on-screen bounds. [driverPosition], a normalized
/// (0..1) point within those bounds, is drawn as a small dot on top so a
/// moving driver doesn't require re-fetching the image.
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
  final Offset? driverPosition;

  const MockMapBackground({
    super.key,
    this.pickup,
    this.dropoff,
    this.driverPosition,
  });

  String _staticMapUrl({
    required bool isDark,
    required int width,
    required int height,
    required bool retina,
  }) {
    final GeoPoint from = pickup ?? _defaultPickup;
    final GeoPoint to = dropoff ?? _defaultDropoff;
    final String style = isDark ? 'dark-v11' : 'streets-v12';
    final String pins =
        'pin-s+0f172a(${from.lng},${from.lat}),'
        'pin-s+f59e0b(${to.lng},${to.lat})';
    final String size = '${width}x$height${retina ? '@2x' : ''}';
    return 'https://api.mapbox.com/styles/v1/mapbox/$style/static/'
        '$pins/auto/$size'
        '?padding=70&access_token=${AppConfig.mapboxAccessToken}';
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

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
          final String url = _staticMapUrl(
            isDark: isDark,
            width: width,
            height: height,
            retina: MediaQuery.of(context).devicePixelRatio > 1,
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
                  alignment: Alignment(
                    driverPosition!.dx * 2 - 1,
                    driverPosition!.dy * 2 - 1,
                  ),
                  child: const _DriverDot(),
                ),
            ],
          );
        },
      ),
    );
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
