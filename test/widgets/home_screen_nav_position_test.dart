import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aligo/core/nav_rail_position.dart';
import 'package:aligo/core/theme/app_theme.dart';
import 'package:aligo/l10n/app_localizations.dart';
import 'package:aligo/widgets/aligo_bottom_nav.dart';

/// Reproduces the same position-driven Row/Column composition
/// `HomeScreen`'s wide-layout branch builds around [AligoNavigationRail],
/// without pulling in the real dashboard/support tabs (which make live
/// network calls HomeScreen's own widget tests would have to stub out).
class _PositionableShell extends StatefulWidget {
  const _PositionableShell();

  @override
  State<_PositionableShell> createState() => _PositionableShellState();
}

class _PositionableShellState extends State<_PositionableShell> {
  NavRailPosition _position = NavRailPosition.left;

  @override
  Widget build(BuildContext context) {
    final items = List.generate(
      4,
      (i) => NavItemData(icon: Icons.circle, selectedIcon: Icons.circle, label: 'Item $i'),
    );
    final rail = AligoNavigationRail(
      items: items,
      selectedIndex: 0,
      onSelect: (_) {},
      onAction: () {},
      collapsed: false,
      onToggleCollapse: () {},
      onLogout: () {},
      logoutLabel: 'Log out',
      position: _position,
      onChangePosition: (value) => setState(() => _position = value),
    );
    const page = Expanded(child: ColoredBox(color: Colors.white, key: Key('page')));

    final body = switch (_position) {
      NavRailPosition.left => Row(children: [rail, page]),
      NavRailPosition.right => Row(children: [page, rail]),
      NavRailPosition.top => Column(children: [rail, page]),
      NavRailPosition.bottom => Column(children: [page, rail]),
    };
    return Scaffold(body: body);
  }
}

void main() {
  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const _PositionableShell(),
      ),
    );
  }

  Future<void> choosePosition(WidgetTester tester, String label) async {
    await tester.tap(find.byIcon(Icons.open_with));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('defaults to a left rail and relocates via its own switcher button', (
    tester,
  ) async {
    await pump(tester);

    expect(find.byIcon(Icons.open_with), findsOneWidget);
    expect(
      tester.getTopLeft(find.byIcon(Icons.open_with)).dx,
      lessThan(tester.getTopLeft(find.byKey(const Key('page'))).dx),
    );

    await choosePosition(tester, 'Right');
    expect(
      tester.getTopLeft(find.byIcon(Icons.open_with)).dx,
      greaterThan(tester.getTopLeft(find.byKey(const Key('page'))).dx),
    );

    await choosePosition(tester, 'Top');
    expect(
      tester.getTopLeft(find.byIcon(Icons.open_with)).dy,
      lessThan(tester.getTopLeft(find.byKey(const Key('page'))).dy),
    );

    await choosePosition(tester, 'Bottom');
    expect(
      tester.getTopLeft(find.byIcon(Icons.open_with)).dy,
      greaterThan(tester.getTopLeft(find.byKey(const Key('page'))).dy),
    );
  });
}
