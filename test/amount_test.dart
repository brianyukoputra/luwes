import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luwes/luwes.dart';

import 'support.dart';

/// Keeps the value a control reports, like an app would.
class _Keep<T> extends StatefulWidget {
  const _Keep(this.start, this.builder);

  final T start;
  final Widget Function(T value, ValueChanged<T> change) builder;

  @override
  State<_Keep<T>> createState() => _KeepState<T>();
}

class _KeepState<T> extends State<_Keep<T>> {
  late T value = widget.start;

  @override
  Widget build(BuildContext context) =>
      widget.builder(value, (next) => setState(() => value = next));
}

void main() {
  group('LStepper', () {
    Widget stepper({int start = 2, int max = 5}) => _Keep<int>(
      start,
      (value, change) => LStepper(
        label: 'Hours',
        value: value,
        max: max,
        format: (value) => '$value hours',
        onChanged: change,
      ),
    );

    testWidgets('changes one step and stops at the ends', (tester) async {
      await show(tester, stepper(start: 4));
      await tester.tap(find.bySemanticsLabel('Increase Hours'));
      await tester.pumpAndSettle();
      expect(find.text('5 hours'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Increase Hours'));
      await tester.pumpAndSettle();
      expect(find.text('5 hours'), findsOneWidget);
    });

    testWidgets('holding repeats until it is let go', (tester) async {
      await show(tester, stepper(start: 0, max: 99));
      final hold = await tester.startGesture(
        tester.getCenter(find.bySemanticsLabel('Increase Hours')),
      );
      await tester.pump(kLongPressTimeout);
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await hold.up();
      await tester.pump();
      final text = tester.widget<Text>(find.textContaining('hours')).data!;
      expect(int.parse(text.split(' ').first), greaterThan(3));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(find.text(text), findsOneWidget);
    });

    testWidgets('its buttons are on the side of the hand', (tester) async {
      double x(String label) =>
          tester.getCenter(find.bySemanticsLabel(label)).dx;
      await show(tester, stepper());
      expect(x('Increase Hours'), greaterThan(x('Decrease Hours')));
      expect(x('Decrease Hours'), greaterThan(195));
      await show(tester, stepper(), hand: LHand.left);
      expect(x('Increase Hours'), lessThan(195));
    });
  });

  group('LSlider', () {
    Widget slider({int? steps, double start = 0.5}) => _Keep<double>(
      start,
      (value, change) => LSlider(
        label: 'Deposit',
        value: value,
        steps: steps,
        format: (value) => '${(value * 100).round()}%',
        onChanged: change,
      ),
    );

    testWidgets('follows a finger and a tap', (tester) async {
      await show(tester, slider());
      final area = tester.getRect(find.byType(LSlider));
      await tester.tapAt(Offset(area.right - 2, area.bottom - 20));
      await tester.pump();
      expect(find.text('100%'), findsOneWidget);
      await tester.dragFrom(
        Offset(area.right - 10, area.bottom - 20),
        const Offset(-600, 0),
      );
      await tester.pump();
      expect(find.text('0%'), findsOneWidget);
    });

    testWidgets('ticks once per step', (tester) async {
      final haptics = recordHaptics(tester);
      await show(tester, slider(steps: 4, start: 0));
      final area = tester.getRect(find.byType(LSlider));
      final finger = await tester.startGesture(
        Offset(area.left + 17, area.bottom - 20),
      );
      for (var i = 0; i < 40; i++) {
        await finger.moveBy(const Offset(9, 0));
        await tester.pump();
      }
      await finger.up();
      expect(find.text('100%'), findsOneWidget);
      expect(haptics.length, 4);
    });

    testWidgets('leaves vertical scrolling alone', (tester) async {
      await show(
        tester,
        ListView(children: [slider(), const SizedBox(height: 2000)]),
        align: null,
      );
      final area = tester.getRect(find.byType(LSlider));
      await tester.dragFrom(
        Offset(area.left + 60, area.bottom - 20),
        const Offset(0, -60),
      );
      await tester.pump();
      expect(find.text('50%'), findsOneWidget);
    });

    testWidgets('works from the keyboard and mirrors with the text', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        await show(
          tester,
          Directionality(textDirection: direction, child: slider(steps: 10)),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.pump();
        expect(find.text('60%'), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();
        final ltr = direction == TextDirection.ltr;
        expect(find.text(ltr ? '70%' : '50%'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('screen readers can adjust it', (tester) async {
      final handle = tester.ensureSemantics();
      await show(tester, slider(steps: 10));
      expect(
        tester.getSemantics(find.byType(LSlider)),
        isSemantics(
          label: 'Deposit',
          value: '50%',
          increasedValue: '60%',
          decreasedValue: '40%',
          isSlider: true,
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      handle.dispose();
    });
  });
}
