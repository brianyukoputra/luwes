import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luwes/luwes.dart';

import 'support.dart';

const _items = [
  LBarItem('Invoices', LIcons.receipt),
  LBarItem('Clients', LIcons.person),
  LBarItem('Reports', LIcons.chart),
  LBarItem('More', LIcons.more),
];

LScreen _screen({
  ValueChanged<int>? onSelect,
  Widget body = const SizedBox(),
  bool bar = true,
}) => LScreen(
  title: 'Invoices',
  body: body,
  status: 'Saved 9:41',
  tools: [
    LTool.search(onPressed: () {}),
    LTool.filter(onPressed: () {}),
  ],
  primary: LButton(label: 'New invoice', icon: LIcons.plus, onPressed: () {}),
  bar: bar
      ? LBar(items: _items, current: 0, onSelect: onSelect ?? (_) {})
      : null,
);

void main() {
  Offset center(WidgetTester tester, String text) =>
      tester.getCenter(find.text(text));

  testWidgets('the main button is on the side of the hand', (tester) async {
    await show(tester, _screen(), align: null);
    expect(center(tester, 'New invoice').dx, greaterThan(195));
    expect(
      center(tester, 'Search').dx,
      lessThan(center(tester, 'New invoice').dx),
    );
    await show(tester, _screen(), hand: LHand.left, align: null);
    expect(center(tester, 'New invoice').dx, lessThan(195));
    expect(
      center(tester, 'Search').dx,
      greaterThan(center(tester, 'New invoice').dx),
    );
  });

  testWidgets('reads top to bottom in one order for both hands', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    for (final hand in LHand.values) {
      await show(
        tester,
        _screen(body: const Text('Lantern Studio')),
        hand: hand,
        align: null,
        size: const Size(430, 932),
      );
      expect(
        tester.semantics.simulatedAccessibilityTraversal().map((n) => n.label),
        containsAllInOrder([
          'Invoices',
          'Lantern Studio',
          'Search',
          'Filter',
          'New invoice',
          'Saved 9:41',
          'Clients',
        ]),
      );
    }
    handle.dispose();
  });

  testWidgets('a long label does not push the tools out of reach', (
    tester,
  ) async {
    await show(
      tester,
      LScreen(
        title: 'Invoices',
        body: const SizedBox(),
        tools: [
          LTool.search(onPressed: () {}),
          LTool.filter(onPressed: () {}),
        ],
        primary: LButton(
          label: 'Create a new invoice for this client',
          onPressed: () {},
        ),
      ),
      align: null,
      size: const Size(430, 932),
    );
    expect(tester.getSize(find.byType(LButton)).width, 210);
  });

  testWidgets('every control in the dock is at least 10 mm tall', (
    tester,
  ) async {
    await show(tester, _screen(), align: null);
    for (final pressable in find.byType(LPressable).evaluate()) {
      expect(
        (pressable.renderObject! as RenderBox).size.height,
        greaterThanOrEqualTo(LTarget.edge),
      );
    }
  });

  for (final size in const [
    Size(320, 568),
    Size(375, 812),
    Size(430, 932),
    Size(844, 390),
    Size(1024, 1366),
  ]) {
    for (final density in LDensity.values) {
      testWidgets('fits $size, ${density.name}', (tester) async {
        await show(
          tester,
          _screen(),
          align: null,
          size: size,
          density: density,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('a screen opened from another one can go back', (tester) async {
    await show(tester, _screen(), align: null);
    expect(find.text('Back'), findsNothing);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) =>
            const LScreen(title: 'Lantern Studio', body: SizedBox()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Lantern Studio'), findsOneWidget);
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Lantern Studio'), findsNothing);
  });

  testWidgets('the keyboard lifts the dock and hides navigation', (
    tester,
  ) async {
    await show(tester, _screen(), align: null);
    expect(find.text('Clients'), findsOneWidget);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pump();
    expect(find.text('Clients'), findsNothing);
    expect(
      tester.getBottomLeft(find.byType(LButton)).dy,
      lessThanOrEqualTo(844 - 300),
    );
  });

  testWidgets('stays clear of the home indicator', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 50, bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(top: 50, bottom: 34);
    await show(tester, _screen(), align: null);
    tester.view.padding = const FakeViewPadding(top: 50, bottom: 34);
    await tester.pump();
    expect(tester.getTopLeft(find.text('Invoices').first).dy, greaterThan(50));
    expect(
      tester.getBottomLeft(find.byType(LBar)).dy,
      lessThanOrEqualTo(844 - 34),
    );
  });
}
