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

void main() {
  Offset center(WidgetTester tester, String text) =>
      tester.getCenter(find.text(text));

  testWidgets('the first item is closest to the hand', (tester) async {
    final bar = LBar(items: _items, current: 0, onSelect: (_) {});
    await show(tester, bar);
    expect(
      center(tester, 'Invoices').dx,
      greaterThan(center(tester, 'More').dx),
    );
    await show(tester, bar, hand: LHand.left);
    expect(center(tester, 'Invoices').dx, lessThan(center(tester, 'More').dx));
  });

  testWidgets('selects by index in both hands', (tester) async {
    for (final hand in LHand.values) {
      final selected = <int>[];
      await show(
        tester,
        LBar(items: _items, current: 0, onSelect: selected.add),
        hand: hand,
      );
      await tester.tap(find.text('Reports'));
      await tester.pumpAndSettle();
      expect(selected, [2]);
    }
  });

  testWidgets('fits a narrow screen', (tester) async {
    await show(
      tester,
      LBar(items: _items, current: 0, onSelect: (_) {}),
      size: const Size(260, 600),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('screen readers keep the order in both hands', (tester) async {
    final handle = tester.ensureSemantics();
    for (final hand in LHand.values) {
      await show(
        tester,
        LBar(items: _items, current: 1, onSelect: (_) {}),
        hand: hand,
      );
      expect(
        tester.semantics.simulatedAccessibilityTraversal().map((n) => n.label),
        containsAllInOrder(['Invoices', 'Clients', 'Reports', 'More']),
      );
    }
    handle.dispose();
  });

  testWidgets('a count is shown and read after the label', (tester) async {
    final handle = tester.ensureSemantics();
    await show(
      tester,
      LBar(
        items: const [
          LBarItem('Invoices', LIcons.receipt, count: 3),
          LBarItem('Clients', LIcons.person, count: 120),
        ],
        current: 1,
        onSelect: (_) {},
      ),
    );
    expect(find.text('3'), findsOneWidget);
    expect(find.text('99+'), findsOneWidget);
    expect(find.bySemanticsLabel('Invoices, 3'), findsOneWidget);
    handle.dispose();
  });
}
