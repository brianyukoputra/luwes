import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luwes/luwes.dart';

void main() {
  Widget app({LTheme? theme, LTheme? darkTheme}) => LuwesApp(
    theme: theme,
    darkTheme: darkTheme,
    hand: LHand.left,
    routes: {
      '/detail': (_) => const LScreen(title: 'Detail', body: SizedBox()),
    },
    home: Builder(
      builder: (context) => LScreen(
        title: 'List',
        body: const Text('Plain text'),
        primary: LButton(
          label: 'Open',
          onPressed: () => Navigator.pushNamed(context, '/detail'),
        ),
      ),
    ),
  );

  Future<void> openDetail(WidgetTester tester) async {
    await tester.pumpWidget(app());
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Detail'), findsOneWidget);
  }

  testWidgets('follows the light or dark setting of the platform', (
    tester,
  ) async {
    LTheme theme() => Luwes.of(tester.element(find.text('Plain text')));
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpWidget(app());
    expect(theme().colors, LColors.spice);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(theme().colors, LColors.spiceDark);

    final brand = LTheme.spice(haptics: false);
    await tester.pumpWidget(app(theme: brand));
    expect(theme(), brand, reason: 'one theme is used for both');
    await tester.pumpWidget(app(theme: brand, darkTheme: LTheme.spiceDark()));
    expect(theme(), LTheme.spiceDark());
  });

  testWidgets('passes the hand on to every screen', (tester) async {
    await openDetail(tester);
    expect(Luwes.handOf(tester.element(find.text('Detail'))), LHand.left);
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('List'), findsOneWidget);
    expect(find.text('Detail'), findsNothing);
  });

  testWidgets('a swipe from the edge goes back, a short one does not', (
    tester,
  ) async {
    await openDetail(tester);
    await tester.dragFrom(const Offset(5, 300), const Offset(150, 0));
    await tester.pumpAndSettle();
    expect(find.text('Detail'), findsOneWidget);

    final finger = await tester.startGesture(const Offset(5, 300));
    await finger.moveBy(const Offset(30, 0));
    await finger.moveBy(const Offset(270, 0));
    await tester.pump();
    expect(
      tester.getTopLeft(find.text('Detail')).dx,
      greaterThan(200),
      reason: 'the screen follows the finger',
    );
    await finger.moveBy(const Offset(200, 0));
    await tester.pump();
    await finger.up();
    await tester.pumpAndSettle();
    expect(find.text('Detail'), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('the edge is left to the system elsewhere', (tester) async {
    await openDetail(tester);
    await tester.dragFrom(const Offset(5, 300), const Offset(700, 0));
    await tester.pumpAndSettle();
    expect(find.text('Detail'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('screens do not slide when people ask for less motion', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app());
    await tester.tap(find.text('Open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    expect(tester.getTopLeft(find.text('Detail')).dx, LSpace.s4);
    await tester.pumpAndSettle();
  });

  testWidgets('works with pages', (tester) async {
    await tester.pumpWidget(
      LuwesApp(
        home: Navigator(
          pages: const [
            LPage<void>(
              child: LScreen(title: 'One', body: SizedBox()),
            ),
            LPage<void>(
              child: LScreen(title: 'Two', body: SizedBox()),
            ),
          ],
          onDidRemovePage: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Two'), findsOneWidget);
    expect(find.text('Back'), findsOneWidget);
  });
}
