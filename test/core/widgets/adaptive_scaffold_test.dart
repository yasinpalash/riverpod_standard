import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/l10n/l10n.dart';
import 'package:neos_finance/core/widgets/adaptive_scaffold.dart';
import 'package:neos_finance/core/widgets/app_bottom_nav.dart';

void main() {
  const tabs = [
    AdaptiveDestination(icon: Icon(Icons.home), label: 'Home'),
    AdaptiveDestination(icon: Icon(Icons.person), label: 'Profile'),
  ];

  Future<void> pump(WidgetTester tester, Size size, Widget scaffold) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: scaffold,
      ),
    );
  }

  testWidgets('destinations: bottom bar on phone', (tester) async {
    await pump(
      tester,
      const Size(400, 800),
      const AdaptiveScaffold(destinations: tabs, body: Text('body')),
    );
    expect(find.byType(AppBottomNav), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
  });

  testWidgets('destinations: rail on tablet, extended on desktop', (
    tester,
  ) async {
    await pump(
      tester,
      const Size(800, 1000),
      const AdaptiveScaffold(destinations: tabs, body: Text('body')),
    );
    expect(find.byType(AppBottomNav), findsNothing);
    expect(
      tester.widget<NavigationRail>(find.byType(NavigationRail)).extended,
      isFalse,
    );

    await pump(
      tester,
      const Size(1300, 900),
      const AdaptiveScaffold(destinations: tabs, body: Text('body')),
    );
    await tester.pump();
    expect(
      tester.widget<NavigationRail>(find.byType(NavigationRail)).extended,
      isTrue,
    );
  });

  testWidgets('selecting a destination reports its index', (tester) async {
    var picked = -1;
    await pump(
      tester,
      const Size(400, 800),
      AdaptiveScaffold(
        destinations: tabs,
        onDestinationSelected: (i) => picked = i,
        body: const Text('body'),
      ),
    );
    await tester.tap(find.text('Profile'));
    expect(picked, 1);
  });

  testWidgets('drawer: modal on phone, permanent panel on tablet', (
    tester,
  ) async {
    const drawer = Drawer(child: Text('menu'));
    await pump(
      tester,
      const Size(400, 800),
      AdaptiveScaffold(
        appBar: AppBar(title: const Text('t')),
        drawer: drawer,
        body: const Text('body'),
      ),
    );
    expect(find.text('menu'), findsNothing);
    expect(find.byIcon(Icons.menu), findsOneWidget);

    await pump(
      tester,
      const Size(900, 800),
      AdaptiveScaffold(
        appBar: AppBar(title: const Text('t')),
        drawer: drawer,
        body: const Text('body'),
      ),
    );
    await tester.pump();
    expect(find.text('menu'), findsOneWidget);
    expect(find.byIcon(Icons.menu), findsNothing);
  });

  testWidgets('maxBodyWidth caps the body on wide screens', (tester) async {
    await pump(
      tester,
      const Size(1300, 900),
      const AdaptiveScaffold(
        maxBodyWidth: 500,
        body: SizedBox.expand(key: Key('b')),
      ),
    );
    expect(tester.getSize(find.byKey(const Key('b'))).width, 500);
  });
}
