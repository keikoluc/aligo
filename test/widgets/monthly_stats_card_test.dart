import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aligo/core/theme/app_theme.dart';
import 'package:aligo/l10n/app_localizations.dart';
import 'package:aligo/models/dashboard_model.dart';
import 'package:aligo/widgets/dashboard/monthly_stats_card.dart';

void main() {
  Future<void> pump(WidgetTester tester, {required bool isShipper}) {
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('uz'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: MonthlyStatsCard(
            stats: const MonthlyStatsModel(count: 3, total: 450000),
            isShipper: isShipper,
          ),
        ),
      ),
    );
  }

  testWidgets('shows earnings wording and the driver-side deliveries count', (tester) async {
    await pump(tester, isShipper: false);
    final l10n = await AppLocalizations.delegate.load(const Locale('uz'));
    expect(find.text(l10n.monthlyEarningsLabel), findsOneWidget);
    expect(find.text(l10n.monthlyDeliveriesCountLabel), findsOneWidget);
    expect(find.text(l10n.monthlySpendingLabel), findsNothing);
    expect(find.text('3'), findsOneWidget);
    expect(find.text(l10n.priceValue('450000')), findsOneWidget);
  });

  testWidgets('shows spending wording and the shipper-side shipments count', (tester) async {
    await pump(tester, isShipper: true);
    final l10n = await AppLocalizations.delegate.load(const Locale('uz'));
    expect(find.text(l10n.monthlySpendingLabel), findsOneWidget);
    expect(find.text(l10n.monthlyShipmentsCountLabel), findsOneWidget);
    expect(find.text(l10n.monthlyEarningsLabel), findsNothing);
  });
}
