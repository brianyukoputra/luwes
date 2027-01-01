import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luwes/luwes.dart';

import 'support.dart';

void main() {
  testWidgets('the whole row turns a switch', (tester) async {
    final haptics = recordHaptics(tester);
    final changes = <bool>[];
    await show(
      tester,
      LSwitch(label: 'Reminders', value: false, onChanged: changes.add),
    );
    expect(tester.getSize(find.byType(LSwitch)).height, LTarget.edge);
    await tester.tap(find.text('Reminders'));
    await tester.pumpAndSettle();
    expect(changes, [true]);
    expect(haptics, ['HapticFeedbackType.selectionClick']);
  });

  testWidgets('on is also shown with a tick, not only with color', (
    tester,
  ) async {
    await show(
      tester,
      LSwitch(label: 'Reminders', value: false, onChanged: (_) {}),
    );
    expect(find.byType(LIcon), findsNothing);
    await show(
      tester,
      LSwitch(label: 'Reminders', value: true, onChanged: (_) {}),
    );
    expect(find.byType(LIcon), findsOneWidget);
  });

  testWidgets('picks one from a list', (tester) async {
    String? chosen;
    await show(
      tester,
      LChoice<String>(
        title: 'Currency',
        options: const [
          LOption('usd', 'US dollar'),
          LOption('idr', 'Indonesian rupiah', hint: 'No decimals'),
        ],
        value: null,
        onChanged: (value) => chosen = value,
      ),
    );
    await tester.tap(find.text('Indonesian rupiah'));
    await tester.pumpAndSettle();
    expect(chosen, 'idr');
  });

  testWidgets('segments share the width and pick one', (tester) async {
    LHand? chosen;
    await show(
      tester,
      LSegments<LHand>(
        label: 'Holding hand',
        options: const [
          LOption(LHand.left, 'Left'),
          LOption(LHand.right, 'Right'),
        ],
        value: LHand.right,
        onChanged: (value) => chosen = value,
      ),
    );
    final sizes = [for (final e in find.byType(LPressable).evaluate()) e.size!];
    expect(sizes[0], sizes[1]);
    expect(sizes[0].height, LTarget.base);
    await tester.tap(find.text('Left'));
    await tester.pumpAndSettle();
    expect(chosen, LHand.left);
  });

  testWidgets('a chip looks smaller than it can be pressed', (tester) async {
    var changes = 0;
    await show(
      tester,
      LChip(label: 'Unpaid', selected: false, onChanged: (_) => changes++),
    );
    final area = tester.getRect(find.byType(LChip));
    expect(area.height, LTarget.base);
    await tester.tapAt(area.topCenter + const Offset(0, 2));
    await tester.pumpAndSettle();
    expect(changes, 1);
  });

  testWidgets('a chosen chip has an edge on every background', (tester) async {
    for (final theme in [LTheme.spice(), LTheme.spiceDark()]) {
      await show(
        tester,
        LChip(label: 'Unpaid', selected: true, onChanged: (_) {}),
        theme: theme,
      );
      await tester.pumpAndSettle();
      final chip = tester.widget<AnimatedContainer>(
        find.descendant(
          of: find.byType(LChip),
          matching: find.byType(AnimatedContainer),
        ),
      );
      final edge = (chip.decoration! as BoxDecoration).border! as Border;
      expect(
        LContrast.ratio(edge.top.color, theme.colors.surface),
        greaterThanOrEqualTo(LContrast.shape),
      );
    }
  });

  testWidgets('screen readers hear the state of each kind', (tester) async {
    final handle = tester.ensureSemantics();
    await show(
      tester,
      SingleChildScrollView(
        child: Column(
          children: [
            LSwitch(label: 'Reminders', value: true, onChanged: (_) {}),
            LCheck(label: 'I agree', value: false, onChanged: (_) {}),
            LChoice<int>(
              options: const [LOption(1, 'One'), LOption(2, 'Two')],
              value: 2,
              onChanged: (_) {},
            ),
            LChip(label: 'Unpaid', selected: true, onChanged: (_) {}),
          ],
        ),
      ),
    );
    SemanticsNode node(String label) =>
        tester.getSemantics(find.bySemanticsLabel(label));
    expect(
      node('Reminders'),
      isSemantics(hasToggledState: true, isToggled: true),
    );
    expect(
      node('I agree'),
      isSemantics(hasCheckedState: true, isChecked: false),
    );
    expect(
      node('Two'),
      isSemantics(isChecked: true, isInMutuallyExclusiveGroup: true),
    );
    expect(node('Unpaid'), isSemantics(isSelected: true));
    handle.dispose();
  });

  for (final (name, theme) in [
    ('light', LTheme.spice()),
    ('dark', LTheme.spiceDark()),
  ]) {
    testWidgets('meets the accessibility guidelines, $name', (tester) async {
      final handle = tester.ensureSemantics();
      await show(
        tester,
        theme: theme,
        SingleChildScrollView(
          child: Column(
            children: [
              for (final change in [(bool _) {}, null]) ...[
                LSwitch(label: 'Switch', value: true, onChanged: change),
                LCheck(label: 'Check', value: true, onChanged: change),
                LChip(label: 'Chip', selected: true, onChanged: change),
                LChip(label: 'Chip off', selected: false, onChanged: change),
              ],
              LSegments<int>(
                options: const [LOption(1, 'One'), LOption(2, 'Two')],
                value: 1,
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      );
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
    });
  }
}
