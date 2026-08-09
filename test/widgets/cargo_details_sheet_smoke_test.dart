import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aligo/core/theme/app_theme.dart';
import 'package:aligo/l10n/app_localizations.dart';
import 'package:aligo/models/cargo_listing_model.dart';
import 'package:aligo/widgets/dashboard/cargo_details_sheet.dart';

void main() {
  const listing = CargoListingModel(
    id: '1',
    cargoType: 'general',
    pickup: GeoPoint(label: 'Qamashi, Qashqadaryo', lat: 0, lng: 0),
    dropoff: GeoPoint(label: 'Termiz, Surxondaryo', lat: 0, lng: 0),
    price: 2131212,
    distanceKm: 366.4,
    status: CargoListingStatus.open,
    createdAt: '2026-01-01T00:00:00Z',
  );

  Future<void> pump(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showCargoDetailsSheet(context, listing, token: 't'),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('opens as a centered Dialog on wide/web widths', (tester) async {
    await pump(tester, const Size(1440, 900));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);

    // The sheet's own scroll view (not the full-bleed Dialog/Align wrapper)
    // should be capped at 85% of the viewport height and vertically
    // centered, not pinned to the bottom edge like the phone bottom sheet.
    final contentRect = tester.getRect(find.byType(SingleChildScrollView));
    expect(contentRect.height, lessThanOrEqualTo(900 * 0.85 + 1));
    expect(contentRect.top, greaterThan(20));
    expect(contentRect.bottom, lessThan(900 - 20));
  });

  testWidgets('opens as a bottom sheet on phone widths', (tester) async {
    await pump(tester, const Size(390, 844));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsNothing);
    expect(find.byType(BottomSheet), findsOneWidget);
  });

  Future<void> pumpWithAccept(WidgetTester tester, {required bool canAccept}) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('uz'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showCargoDetailsSheet(
                  context,
                  listing,
                  token: 't',
                  canAccept: canAccept,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('offers an accept button when canAccept is set (driver browsing an open load)', (
    tester,
  ) async {
    await pumpWithAccept(tester, canAccept: true);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final AppLocalizations l10n = await AppLocalizations.delegate.load(const Locale('uz'));
    expect(find.text(l10n.acceptButton), findsOneWidget);
  });

  testWidgets('has no accept button when canAccept is false (e.g. a shipper previewing the market)', (
    tester,
  ) async {
    await pumpWithAccept(tester, canAccept: false);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final AppLocalizations l10n = await AppLocalizations.delegate.load(const Locale('uz'));
    expect(find.text(l10n.acceptButton), findsNothing);
  });
}
