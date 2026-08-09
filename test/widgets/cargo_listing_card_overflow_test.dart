import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aligo/core/theme/app_theme.dart';
import 'package:aligo/l10n/app_localizations.dart';
import 'package:aligo/models/cargo_listing_model.dart';
import 'package:aligo/widgets/dashboard/cargo_listing_card.dart';

// Regression coverage for two overflow bugs found together: the card's
// weight/distance/ETA row used a plain Row (no wrapping), which clipped
// for a realistic long-haul listing instead of wrapping to a second line;
// and dashboard_home_body.dart's _HorizontalList heights (170 for both
// urgent and non-urgent cards) were sized for an earlier, shorter version
// of this card and had started clipping the "Batafsil" button off the
// bottom. Both showed up as visible overflow/clipping on a phone screen.
void main() {
  // Long-ish route labels and a multi-hour ETA — the case that actually
  // overflowed before these fixes (a short "Tashkent -> Samarkand, 20 min"
  // listing never would have).
  const listing = CargoListingModel(
    id: '1',
    cargoType: 'construction',
    pickup: GeoPoint(label: 'Termiz, Surxondaryo, Uzbekistan', lat: 0, lng: 0),
    dropoff: GeoPoint(label: 'Tashkent, Uzbekistan', lat: 0, lng: 0),
    price: 2741000,
    weightTons: 6.0,
    distanceKm: 483.9,
    routeDistanceKm: 483.9,
    routeDurationMin: 645,
    pickupDeadline: '2099-01-01T00:00:00Z',
    status: CargoListingStatus.open,
    createdAt: '2026-01-01T00:00:00Z',
    recommended: true,
  );

  Future<void> pumpAt(WidgetTester tester, double height, {required bool urgent}) {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SizedBox(
            height: height,
            child: CargoListingCard(listing: listing, urgent: urgent, token: 't'),
          ),
        ),
      ),
    );
  }

  testWidgets(
    'the urgent card fits within dashboard_home_body\'s 370 _HorizontalList height for a long-haul listing',
    (tester) async {
      await pumpAt(tester, 370, urgent: true);
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'the non-urgent card fits within dashboard_home_body\'s 270 _HorizontalList height for a long-haul listing',
    (tester) async {
      await pumpAt(tester, 270, urgent: false);
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
    },
  );
}
