import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luwes/luwes.dart';

import 'support.dart';

String? _phone(String value) {
  final left = 10 - value.replaceAll(RegExp(r'\D'), '').length;
  return left > 0 ? '$left more digits needed' : null;
}

String? _required(String value) =>
    value.trim().isEmpty ? 'Enter the client name' : null;

void main() {
  final input = find.byType(EditableText);

  testWidgets('is 9.2 mm tall with a label that stays', (tester) async {
    await show(tester, LField(label: 'Client name', hint: 'As on the invoice'));
    expect(find.text('Client name'), findsOneWidget);
    expect(find.text('As on the invoice'), findsOneWidget);
    await tester.enterText(input, 'Lantern Studio');
    await tester.pump();
    expect(find.text('Client name'), findsOneWidget);
    final box = find.descendant(
      of: find.byType(LField),
      matching: find.byType(DecoratedBox),
    );
    expect(tester.getSize(box.first).height, greaterThanOrEqualTo(58));
  });

  testWidgets('stays quiet, then helps until it is right', (tester) async {
    var sent = 0;
    await show(
      tester,
      LForm(
        onSubmit: () => sent++,
        builder: (context, submit) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LField(label: 'Phone number', validate: _phone),
            LButton(label: 'Save', onPressed: submit),
          ],
        ),
      ),
    );
    await tester.enterText(input, '555 0134');
    await tester.pump();
    expect(find.textContaining('needed'), findsNothing);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('3 more digits needed'), findsOneWidget);
    expect(sent, 0);

    await tester.enterText(input, '555 01345');
    await tester.pump();
    expect(find.text('2 more digits needed'), findsOneWidget);

    await tester.enterText(input, '555 0134 567');
    await tester.pump();
    expect(find.textContaining('needed'), findsNothing);
    expect(find.text('Looks right'), findsOneWidget);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(sent, 1);
  });

  testWidgets('can say so when the field is left instead', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await show(
      tester,
      LField(
        label: 'Phone number',
        validate: _phone,
        validateOn: LValidate.blur,
        focusNode: focus,
      ),
    );
    await tester.enterText(input, '555');
    await tester.pump();
    expect(find.textContaining('needed'), findsNothing);
    focus.unfocus();
    await tester.pump();
    await tester.pump();
    expect(find.text('7 more digits needed'), findsOneWidget);
  });

  testWidgets('submitting moves focus to the first wrong field', (
    tester,
  ) async {
    final haptics = recordHaptics(tester);
    final name = FocusNode(), phone = FocusNode();
    addTearDown(name.dispose);
    addTearDown(phone.dispose);
    await show(
      tester,
      LForm(
        onSubmit: () {},
        builder: (context, submit) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LField(label: 'Note'),
            LField(label: 'Name', validate: _required, focusNode: name),
            LField(label: 'Phone', validate: _phone, focusNode: phone),
            LButton(label: 'Save', onPressed: submit),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(name.hasFocus, isTrue);
    expect(haptics, contains('HapticFeedbackType.errorNotification'));
  });

  testWidgets('a wrong form never reads as sent', (tester) async {
    final work = Completer<void>();
    await show(
      tester,
      LForm(
        onSubmit: () => work.future,
        builder: (context, submit) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LField(label: 'Name', validate: _required),
            LButton(label: 'Save', doneLabel: 'Saved', onPressed: submit),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);

    await tester.enterText(input, 'Lantern');
    await tester.tap(find.text('Save'));
    work.complete();
    await tester.pump();
    await tester.pump();
    expect(find.text('Saved'), findsOneWidget);
    await tester.pump(LButton.doneFor);
  });

  testWidgets('follows its controller both ways', (tester) async {
    final text = TextEditingController(text: 'a');
    addTearDown(text.dispose);
    final changes = <String>[];
    final key = GlobalKey<FormFieldState<String>>();
    await show(
      tester,
      LField(key: key, label: 'Name', controller: text, onChanged: changes.add),
    );
    await tester.enterText(input, 'ab');
    expect(text.text, 'ab');
    expect(changes, ['ab']);
    text.text = 'abc';
    await tester.pump();
    expect(key.currentState!.value, 'abc');
    key.currentState!.reset();
    await tester.pump();
    expect(text.text, 'a');
  });

  testWidgets('tapping the label or the edge opens the field', (tester) async {
    await show(tester, LField(label: 'Name'));
    bool focused() => tester.widget<EditableText>(input).focusNode.hasFocus;
    await tester.tap(find.text('Name'));
    await tester.pump();
    expect(focused(), isTrue);
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pump();
    expect(focused(), isFalse);
    await tester.tapAt(tester.getRect(input).topLeft - const Offset(8, 8));
    await tester.pump();
    expect(focused(), isTrue);
  });

  testWidgets('a unit keeps its width and leaves the rest to the text', (
    tester,
  ) async {
    await show(tester, LField(label: 'Weight', before: '±', after: 'kg'));
    final text = tester.getRect(input);
    expect(tester.getRect(find.text('±')).right, text.left - LSpace.s2);
    expect(tester.getRect(find.text('kg')).left, text.right + LSpace.s2);
    expect(tester.getRect(find.text('kg')).right, 390 - LSpace.s4);
  });

  testWidgets('a unit can change while people type', (tester) async {
    final text = TextEditingController();
    addTearDown(text.dispose);
    for (final (before, after) in const [
      (null, null),
      (r'$', null),
      (r'$', 'an hour'),
      (null, 'an hour'),
      (null, null),
    ]) {
      await show(
        tester,
        LField(label: 'Price', controller: text, before: before, after: after),
      );
      await tester.enterText(input, '${text.text}5');
      await tester.pump();
      expect(tester.takeException(), isNull, reason: '$before $after');
      expect(find.text(r'$'), before == null ? findsNothing : findsOneWidget);
    }
    expect(text.text, '55555');
  });

  testWidgets('a long unit never pushes the text out', (tester) async {
    const long = 'for every hour that somebody works on it';
    await show(tester, LField(label: 'Price', before: long, after: long));
    expect(tester.takeException(), isNull);
    expect(tester.getSize(input).width, greaterThan(70));
    await tester.enterText(input, '120');
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('a secret can be shown and hidden', (tester) async {
    await show(tester, LField(label: 'Password', secret: true));
    bool hidden() => tester.widget<EditableText>(input).obscureText;
    expect(hidden(), isTrue);
    await tester.tap(find.byType(LIconButton));
    await tester.pumpAndSettle();
    expect(hidden(), isFalse);
  });

  testWidgets('a long press selects a word and offers to copy it', (
    tester,
  ) async {
    await show(tester, LField(label: 'Name', initialValue: 'Lantern Studio'));
    await tester.longPressAt(tester.getTopLeft(input) + const Offset(20, 10));
    await tester.pumpAndSettle();
    final field = tester.widget<EditableText>(input);
    expect(
      field.controller.selection.textInside(field.controller.text),
      'Lantern',
    );
    expect(find.text('Copy'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && '${w.painter}'.contains('_DropPainter'),
      ),
      findsNWidgets(2),
      reason: 'one handle at each end of the selection',
    );
    for (final button in find.byType(LPressable).evaluate()) {
      expect(button.size!.height, greaterThanOrEqualTo(LTarget.base));
    }

    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await tester.tap(find.text('Copy'));
    await tester.pumpAndSettle();
    expect(copied, 'Lantern');
  });

  testWidgets('is one labelled text field to screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await show(
      tester,
      LField(label: 'Client name', initialValue: 'Lantern Studio'),
    );
    final node = tester.getSemantics(find.bySemanticsLabel('Client name'));
    expect(node, isSemantics(isTextField: true, value: 'Lantern Studio'));
    expect(node.rect.height, greaterThanOrEqualTo(54));
    handle.dispose();
  });

  for (final theme in [LTheme.spice(), LTheme.spiceDark()]) {
    testWidgets('errors are readable, ${theme.colors.surface}', (tester) async {
      final handle = tester.ensureSemantics();
      await show(
        tester,
        theme: theme,
        LField(
          label: 'Phone number',
          hint: 'At least 10 digits',
          initialValue: '555',
          validate: _phone,
          validateOn: LValidate.blur,
        ),
      );
      tester.state<FormFieldState<String>>(find.byType(LField)).validate();
      await tester.pump();
      expect(find.text('7 more digits needed'), findsOneWidget);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  }
}
