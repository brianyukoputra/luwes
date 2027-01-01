import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luwes/luwes.dart';

import 'support.dart';

void main() {
  testWidgets('is 9.2 mm tall, or 14 mm while walking', (tester) async {
    final button = LButton(label: 'Send', onPressed: () {});
    await show(tester, button);
    expect(tester.getSize(find.byType(LButton)).height, LTarget.base);
    await show(tester, button, density: LDensity.walking);
    expect(tester.getSize(find.byType(LButton)).height, LTarget.walking);
  });

  testWidgets('grows with the text size people choose', (tester) async {
    await show(
      tester,
      MediaQuery.withClampedTextScaling(
        minScaleFactor: 3,
        maxScaleFactor: 3,
        child: LButton(label: 'Send invoice to the client', onPressed: () {}),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(LButton)).height, greaterThan(100));
  });

  testWidgets('quick work shows no progress', (tester) async {
    final work = Completer<void>();
    var presses = 0;
    await show(
      tester,
      LButton(
        label: 'Send invoice',
        busyLabel: 'Sending',
        onPressed: () {
          presses++;
          return work.future;
        },
      ),
    );
    await tester.tap(find.byType(LButton));
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.text('Send invoice'), findsOneWidget);

    // A second press while it works does nothing.
    await tester.tap(find.byType(LButton));
    expect(presses, 1);

    work.complete();
    await tester.pumpAndSettle();
    await tester.tap(find.byType(LButton));
    expect(presses, 2);
    await tester.pumpAndSettle();
  });

  testWidgets('slow work is shown, then confirmed', (tester) async {
    final work = Completer<void>();
    await show(
      tester,
      LButton(
        label: 'Send invoice',
        busyLabel: 'Sending',
        doneLabel: 'Sent',
        onPressed: () => work.future,
      ),
    );
    await tester.tap(find.byType(LButton));
    await tester.pump(LTiming.quiet);
    await tester.pump();
    expect(find.text('Sending'), findsOneWidget);

    work.complete();
    await tester.pump();
    await tester.pump();
    expect(find.text('Sent'), findsOneWidget);

    await tester.pump(LButton.doneFor);
    await tester.pump();
    expect(find.text('Send invoice'), findsOneWidget);
  });

  testWidgets('can lose its done label while it shows', (tester) async {
    Widget button(String? doneLabel) =>
        LButton(label: 'Copy', doneLabel: doneLabel, onPressed: () async {});
    await show(tester, button('Copied'));
    await tester.tap(find.byType(LButton));
    await tester.pump();
    await tester.pump();
    expect(find.text('Copied'), findsOneWidget);
    await show(tester, button(null));
    expect(find.text('Copy'), findsOneWidget);
    await tester.pump(LButton.doneFor);
  });

  testWidgets('known progress is written as a percentage', (tester) async {
    final progress = ValueNotifier(0.2);
    addTearDown(progress.dispose);
    final work = Completer<void>();
    await show(
      tester,
      LButton(
        label: 'Upload',
        busyLabel: 'Uploading',
        progress: progress,
        onPressed: () => work.future,
      ),
    );
    await tester.tap(find.byType(LButton));
    await tester.pump(LTiming.quiet);
    await tester.pump();
    expect(find.text('Uploading 20%'), findsOneWidget);
    progress.value = 0.655;
    await tester.pump();
    expect(find.text('Uploading 66%'), findsOneWidget);
    work.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('failed work is reported and can be tried again', (tester) async {
    var presses = 0;
    final errors = <Object>[];
    await runZonedGuarded(() async {
      await show(
        tester,
        LButton(
          label: 'Send',
          doneLabel: 'Sent',
          onPressed: () async {
            presses++;
            throw StateError('offline');
          },
        ),
      );
      await tester.tap(find.byType(LButton));
      await tester.pumpAndSettle();
    }, (error, _) => errors.add(error));
    final caught = tester.takeException() ?? errors.single;
    expect(caught, isA<StateError>());
    expect(find.text('Sent'), findsNothing);
    expect(find.text('Send'), findsOneWidget);
    expect(presses, 1);
  });

  testWidgets('keeps keyboard focus while it works', (tester) async {
    final work = Completer<void>();
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await show(
      tester,
      LButton(
        label: 'Send',
        focusNode: focus,
        autofocus: true,
        onPressed: () => work.future,
      ),
    );
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump(const Duration(milliseconds: 500));
    expect(focus.hasFocus, isTrue);
    work.complete();
    await tester.pumpAndSettle();
    expect(focus.hasFocus, isTrue);
  });

  for (final theme in [LTheme.spice(), LTheme.spiceDark()]) {
    final name = theme == LTheme.spice() ? 'light' : 'dark';
    testWidgets('meets the accessibility guidelines, $name', (tester) async {
      final handle = tester.ensureSemantics();
      await show(
        tester,
        theme: theme,
        Column(
          mainAxisSize: MainAxisSize.min,
          spacing: LSpace.s4,
          children: [
            LButton(label: 'Send', icon: LIcons.send, onPressed: () {}),
            LButton.quiet(label: 'Save draft', onPressed: () {}),
            LButton.danger(label: 'Delete', onPressed: () {}),
            const LButton(label: 'Not yet', onPressed: null),
            LIconButton(icon: LIcons.close, label: 'Close', onPressed: () {}),
          ],
        ),
      );
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  }

  testWidgets('an icon button is read by its label', (tester) async {
    final handle = tester.ensureSemantics();
    await show(
      tester,
      LIconButton(
        icon: LIcons.trash,
        label: 'Delete invoice',
        danger: true,
        onPressed: () {},
      ),
    );
    expect(find.bySemanticsLabel('Delete invoice'), findsOneWidget);
    expect(tester.getSize(find.byType(LIconButton)), const Size(58, 58));
    handle.dispose();
  });
}
