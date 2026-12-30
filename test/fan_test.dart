import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luwes/luwes.dart';

import 'support.dart';

void main() {
  late List<String> chosen;
  setUp(() => chosen = []);

  Widget screen(int count) => LScreen(
    title: 'Invoices',
    body: const SizedBox(),
    primary: LFan(
      label: 'New',
      items: [
        for (final (name, icon) in const [
          ('Invoice', LIcons.receipt),
          ('Proposal', LIcons.tag),
          ('Client', LIcons.person),
          ('Receipt', LIcons.camera),
        ].take(count))
          LFanItem(name, icon, onPressed: () => chosen.add(name)),
      ],
    ),
  );

  Future<void> open(
    WidgetTester tester, {
    int count = 4,
    LHand hand = LHand.right,
    Size size = const Size(390, 844),
  }) async {
    await show(tester, screen(count), align: null, hand: hand, size: size);
    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();
  }

  List<Rect> choices(WidgetTester tester) => [
    for (final e in find.byType(LPressable).evaluate())
      if (e.size == const Size(76, 76))
        tester.getRect(find.byElementPredicate((x) => x == e)),
  ];

  for (final hand in LHand.values) {
    for (final count in [2, 3, 4]) {
      testWidgets('$count choices never touch and stay on screen, $hand', (
        tester,
      ) async {
        await open(
          tester,
          count: count,
          hand: hand,
          size: const Size(320, 568),
        );
        final rects = choices(tester);
        expect(rects, hasLength(count));
        for (final (i, a) in rects.indexed) {
          expect(
            const Rect.fromLTWH(0, 0, 320, 568).contains(a.topLeft),
            isTrue,
          );
          expect(
            const Rect.fromLTWH(0, 0, 320, 568).contains(a.bottomRight),
            isTrue,
          );
          for (final b in rects.skip(i + 1)) {
            expect(a.inflate(3.5).overlaps(b.inflate(3.5)), isFalse);
          }
        }
      });
    }
  }

  testWidgets('every choice is equally far from the thumb', (tester) async {
    await open(tester);
    final button = tester.getRect(find.byType(LFan));
    final thumb = Offset(button.right - 38, button.top - 46);
    final far = [for (final r in choices(tester)) (r.center - thumb).distance];
    for (final d in far) {
      expect(d, closeTo(far.first, 1));
    }
  });

  testWidgets('closes, then does what was chosen', (tester) async {
    await open(tester);
    await tester.tap(find.text('Client'));
    await tester.pumpAndSettle();
    expect(chosen, ['Client']);
    expect(find.text('Client'), findsNothing);
  });

  testWidgets('closes with escape, outside or back, without a choice', (
    tester,
  ) async {
    for (final close in <Future<void> Function()>[
      () => tester.sendKeyEvent(LogicalKeyboardKey.escape),
      () => tester.tapAt(const Offset(40, 100)),
      () => tester.binding.handlePopRoute(),
    ]) {
      await open(tester);
      expect(find.text('Client'), findsOneWidget);
      await close();
      await tester.pumpAndSettle();
      expect(find.text('Client'), findsNothing);
      expect(find.text('Invoices'), findsOneWidget);
    }
    expect(chosen, isEmpty);
  });
}
