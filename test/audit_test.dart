import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luwes/luwes.dart';
import 'package:luwes/src/audit.dart';

void main() {
  /// A small button in a corner, in an app without Luwes components.
  Widget plain(Alignment at, {double size = 40, VoidCallback? onTap}) =>
      WidgetsApp(
        color: const Color(0xFF000000),
        builder: (context, _) => Align(
          alignment: at,
          child: Semantics(
            container: true,
            label: 'Menu',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap ?? () {},
              child: SizedBox.square(dimension: size),
            ),
          ),
        ),
      );

  String summary(WidgetTester tester) {
    final paint = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .firstWhere((p) => '${p.painter}'.contains('_AuditPainter'));
    return (paint.painter! as dynamic).summary as String;
  }

  Future<void> audit(WidgetTester tester, Widget app, {LAudit? as}) async {
    tester.view
      ..devicePixelRatio = 3
      ..physicalSize = const Size(430, 932) * 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(as ?? LAudit(child: app));
    await tester.pumpAndSettle();
  }

  testWidgets('finds a target that is too small and too far', (tester) async {
    await audit(tester, plain(Alignment.topLeft));
    expect(summary(tester), '1 targets, 1 under 9.2 mm, 1 out of easy reach');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('has nothing to say about a good one', (tester) async {
    await audit(tester, plain(Alignment.bottomRight, size: 58));
    expect(summary(tester), '1 targets, 0 under 9.2 mm, 0 out of easy reach');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the same place is far for the other hand', (tester) async {
    final app = plain(Alignment.bottomRight, size: 58);
    await audit(
      tester,
      app,
      as: LAudit(hand: LHand.left, child: app),
    );
    expect(summary(tester), endsWith('1 out of easy reach'));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a screen made with Luwes passes, for both hands', (
    tester,
  ) async {
    for (final hand in LHand.values) {
      final app = LuwesApp(
        hand: hand,
        home: LScreen(
          title: 'Invoices',
          body: const SizedBox(),
          tools: [
            LTool.search(onPressed: () {}),
            LTool.filter(onPressed: () {}),
          ],
          primary: LButton(label: 'New invoice', onPressed: () {}),
          bar: LBar(
            items: const [
              LBarItem('Invoices', LIcons.receipt),
              LBarItem('Clients', LIcons.person),
              LBarItem('Reports', LIcons.chart),
              LBarItem('More', LIcons.more),
            ],
            current: 0,
            onSelect: (_) {},
          ),
        ),
      );
      await audit(
        tester,
        app,
        as: LAudit(hand: hand, child: app),
      );
      expect(summary(tester), '7 targets, 0 under 9.2 mm, 0 out of easy reach');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a row scrolled halfway out is not too small', (tester) async {
    final list = ScrollController();
    addTearDown(list.dispose);
    final app = LuwesApp(
      home: LScreen(
        title: 'Invoices',
        body: ListView(
          controller: list,
          children: [
            for (var i = 0; i < 30; i++)
              LRow(title: 'Invoice $i', onPressed: () {}),
          ],
        ),
      ),
    );
    await audit(tester, app);
    for (final offset in [0.0, 40.0, 50.0, 60.0]) {
      list.jumpTo(offset);
      await tester.pumpAndSettle();
      expect(summary(tester), contains(' 0 under 9.2 mm'), reason: '$offset');
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a small button in a list is still found', (tester) async {
    await audit(
      tester,
      LuwesApp(
        home: LScreen(
          title: 'Invoices',
          body: ListView(
            children: [
              const SizedBox(height: 100),
              Semantics(
                container: true,
                label: 'Delete',
                child: GestureDetector(
                  onTap: () {},
                  child: const SizedBox(height: 30),
                ),
              ),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      ),
    );
    expect(summary(tester), startsWith('1 targets, 1 under 9.2 mm'));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('never gets in the way of the app', (tester) async {
    var taps = 0;
    await audit(tester, plain(Alignment.center, onTap: () => taps++));
    await tester.tapAt(const Offset(215, 466));
    expect(taps, 1);
    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('can be turned off', (tester) async {
    await tester.pumpWidget(
      LAudit(enabled: false, child: plain(Alignment.center)),
    );
    expect(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && '${w.painter}'.contains('_AuditPainter'),
      ),
      findsNothing,
    );
  });

  test('measures in millimeters', () {
    const target = AuditTarget('', Rect.fromLTWH(0, 0, 40, 90), far: false);
    expect(target.millimeters, closeTo(6.35, 0.01));
    expect(target.small, isTrue);
  });
}
