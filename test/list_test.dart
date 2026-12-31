import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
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

  testWidgets('a short value leaves the rest of the row to the title', (
    tester,
  ) async {
    await show(
      tester,
      const LRow(title: 'Harbor City Library of Music', value: r'$5'),
    );
    final title = tester.getRect(find.text('Harbor City Library of Music'));
    final value = tester.getRect(find.text(r'$5'));
    expect(title.width, greaterThan(195));
    expect(value.right, 390 - LSpace.s4);
    expect(value.center.dy, title.center.dy);
  });

  testWidgets('a long value wraps and gets half of the row at most', (
    tester,
  ) async {
    const long = 'English, as it is written in the United Kingdom';
    await show(
      tester,
      const LRow(
        leading: LAvatar('Language'),
        title: 'Language',
        value: long,
        chevron: true,
      ),
      size: const Size(320, 640),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.text(long)).width, lessThan(120));
    expect(tester.getSize(find.text(long)).height, greaterThan(24));
  });

  testWidgets('a row survives very large text and right-to-left', (
    tester,
  ) async {
    await show(
      tester,
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(3)),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: LRow(
            title: 'Lantern Studio',
            value: r'$6,500',
            onPressed: () {},
          ),
        ),
      ),
      size: const Size(320, 640),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(find.text(r'$6,500')).right,
      lessThan(tester.getRect(find.text('Lantern Studio')).left),
    );
  });

  testWidgets('a row can be measured before it is laid out', (tester) async {
    await show(
      tester,
      const IntrinsicHeight(
        child: IntrinsicWidth(
          child: LRow(title: 'Lantern Studio', value: r'$6,500'),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(LRow)).height, LTarget.edge);
    expect(tester.getSize(find.text('Lantern Studio')).height, 24);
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
