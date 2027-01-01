import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luwes/luwes.dart';

import 'support.dart';

void main() {
  late LPressState state;
  LPressable pressable(VoidCallback? onPressed, {bool autofocus = false}) =>
      LPressable(
        onPressed: onPressed,
        autofocus: autofocus,
        builder: (context, s) {
          state = s;
          return const SizedBox(width: 10, height: 10);
        },
      );

  testWidgets('is at least 9.2 mm whatever it contains', (tester) async {
    await show(tester, pressable(() {}));
    expect(tester.getSize(find.byType(LPressable)), const Size(58, 58));
  });

  testWidgets('shows the press on the next frame inside a list', (
    tester,
  ) async {
    await show(
      tester,
      ListView(children: [pressable(() {}), const SizedBox(height: 2000)]),
      align: null,
    );
    final touch = await tester.startGesture(const Offset(100, 20));
    await tester.pump(const Duration(milliseconds: 16));
    expect(state.press, 1);

    // Scrolling away from it lets go without a tap.
    await touch.moveBy(const Offset(0, -30));
    await tester.pump();
    await tester.pump(LTiming.release);
    expect(state.press, 0);
    await touch.up();
  });

  testWidgets('presses once and vibrates once', (tester) async {
    final haptics = recordHaptics(tester);
    var presses = 0;
    await show(tester, pressable(() => presses++));
    await tester.tap(find.byType(LPressable));
    await tester.pumpAndSettle();
    expect(presses, 1);
    expect(haptics, ['HapticFeedbackType.lightImpact']);
  });

  testWidgets('vibration can be turned off', (tester) async {
    final haptics = recordHaptics(tester);
    await show(tester, pressable(() {}), theme: LTheme.spice(haptics: false));
    await tester.tap(find.byType(LPressable));
    await tester.pumpAndSettle();
    expect(haptics, isEmpty);
  });

  testWidgets('works from the keyboard and shows a ring', (tester) async {
    var presses = 0;
    await show(tester, pressable(() => presses++, autofocus: true));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(presses, 2);
    expect(tester.widget<LFocusRing>(find.byType(LFocusRing)).visible, isTrue);
  });

  testWidgets('does nothing when disabled', (tester) async {
    await show(tester, pressable(null));
    await tester.tap(find.byType(LPressable));
    await tester.pump();
    expect(state.enabled, isFalse);
    expect(state.press, 0);
  });

  testWidgets('tells screen readers what it is', (tester) async {
    final handle = tester.ensureSemantics();
    await show(
      tester,
      LPressable(
        onPressed: () {},
        label: 'Archive',
        selected: true,
        builder: (context, _) => const Text('A'),
      ),
    );
    expect(
      tester.getSemantics(find.byType(LPressable)),
      matchesSemantics(
        label: 'Archive',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });
}
