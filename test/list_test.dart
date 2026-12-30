import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luwes/luwes.dart';

import 'support.dart';

void main() {
  testWidgets('a row is at least 10 mm tall, or 14 mm while walking', (
    tester,
  ) async {
    const row = LRow(title: 'Lantern Studio');
    await show(tester, row);
    expect(tester.getSize(find.byType(LRow)).height, LTarget.edge);
    await show(tester, row, density: LDensity.walking);
    expect(tester.getSize(find.byType(LRow)).height, LTarget.walking);
  });

  testWidgets('the row and its trailing button are separate targets', (
    tester,
  ) async {
    final pressed = <String>[];
    await show(
      tester,
      LGroup(
        children: [
          LRow(
            title: 'Lantern Studio',
            onPressed: () => pressed.add('open'),
            trailing: LIconButton(
              icon: LIcons.trash,
              label: 'Delete Lantern Studio invoice',
              onPressed: () => pressed.add('delete'),
            ),
          ),
        ],
      ),
    );
    await tester.tap(find.text('Lantern Studio'));
    await tester.tap(find.byType(LIconButton));
    await tester.pumpAndSettle();
    expect(pressed, ['open', 'delete']);
  });

  testWidgets('a row is read as one thing', (tester) async {
    final handle = tester.ensureSemantics();
    await show(
      tester,
      LRow(
        title: 'Lantern Studio',
        subtitle: 'Due tomorrow',
        value: r'$6,500',
        leading: const LAvatar('Lantern Studio'),
        onPressed: () {},
      ),
    );
    expect(
      tester.getSemantics(find.byType(LPressable)),
      isSemantics(
        label: 'Lantern Studio\nDue tomorrow\n\$6,500',
        isButton: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('the focus ring of a row stays inside the card', (tester) async {
    await show(
      tester,
      LGroup(
        children: [LRow(title: 'One', onPressed: () {})],
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final ring = tester.widget<LFocusRing>(find.byType(LFocusRing));
    expect(ring.visible, isTrue);
    expect(ring.inside, isTrue);
  });

  test('initials use the first and last word', () {
    expect(LAvatar.initialsOf('Lantern Studio'), 'LS');
    expect(LAvatar.initialsOf('  harbor city library '), 'HL');
    expect(LAvatar.initialsOf('Copper'), 'C');
    expect(LAvatar.initialsOf(''), '');
  });
}
