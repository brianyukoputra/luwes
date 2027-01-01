import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luwes/luwes.dart';
import 'package:luwes_example/catalog/catalog_screen.dart';
import 'package:luwes_example/catalog/icons_screen.dart';
import 'package:luwes_example/catalog/part.dart';
import 'package:luwes_example/catalog/part_screen.dart';
import 'package:luwes_example/catalog/sample.dart';
import 'package:luwes_example/catalog/shrinking_header.dart';
import 'package:luwes_example/clients.dart';
import 'package:luwes_example/data.dart';
import 'package:luwes_example/home.dart';
import 'package:luwes_example/invoices.dart';
import 'package:luwes_example/main.dart';

/// Every button in the catalog and the invoice app has to do something that
/// people can see.
void main() {
  /// Every word on the screen, also those for screen readers, and what is
  /// chosen, on or ticked.
  String seen(WidgetTester tester) => [
    for (final widget in tester.widgetList(
      find.byWidgetPredicate((w) => w is RichText || w is LPressable),
    ))
      switch (widget) {
        RichText(:final text) => text.toPlainText(),
        LPressable(
          :final label,
          :final selected,
          :final toggled,
          :final checked,
        ) =>
          '$label $selected $toggled $checked',
        _ => '',
      },
  ].join('\n');

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> press(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).last);
    await settle(tester);
  }

  /// Opens a screen once for each of its buttons, presses that button, and
  /// expects something to change. Returns how many it pressed.
  Future<int> pressAll(
    WidgetTester tester,
    String where,
    Future<void> Function() open, {
    Finder? within,
  }) async {
    Finder buttons() {
      final all = find.byType(LPressable);
      return (within == null ? all : find.descendant(of: within, matching: all))
          .hitTestable();
    }

    await open();
    final count = buttons().evaluate().length;
    var pressed = 0;
    for (var i = 0; i < count; i++) {
      if (i > 0) await open();
      final button = tester.widget<LPressable>(buttons().at(i));
      if (button.onPressed == null) continue;
      final words = find.descendant(
        of: buttons().at(i),
        matching: find.byType(RichText),
      );
      final name = [
        button.label,
        for (final word in tester.widgetList<RichText>(words))
          word.text.toPlainText(),
      ].nonNulls.join(' ');
      // The chosen one of a group may stay as it is, except in the catalog.
      final chosen =
          button.selected ?? (button.exclusive ?? false) && button.checked!;
      final before = seen(tester);
      await tester.tap(buttons().at(i));
      await settle(tester);
      expect(tester.takeException(), isNull, reason: '$where: $name');
      if (seen(tester) == before && !(chosen && within == null)) {
        // Work in progress shows after a second.
        await tester.pump(const Duration(seconds: 1));
        expect(seen(tester), isNot(before), reason: '$where: "$name" is dead');
      }
      pressed++;
    }
    return pressed;
  }

  Future<void> start(
    WidgetTester tester,
    Widget home, {
    Size size = const Size(430, 1600),
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(tester.view.reset);
    book = Book();
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(ExampleApp(home: home));
    await settle(tester);
  }

  /// Lets timers of buttons and progress bars run out.
  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 20));
  }

  for (final part in [for (final group in catalog) ...group.parts]) {
    testWidgets('${part.name}: no dead button in any case', (tester) async {
      for (final example in part.cases) {
        await pressAll(
          tester,
          '${part.name}, ${example.label}',
          () async {
            await start(tester, PartScreen(part));
            await press(tester, example.label);
          },
          within: part.place == Place.dock
              ? find.byType(LFan)
              : find.byType(ShrinkingHeader),
        );
      }
      await finish(tester);
    });
  }

  testWidgets('every button is in sight when a case opens', (tester) async {
    for (final size in const [Size(360, 640), Size(390, 664)]) {
      for (final part in [for (final group in catalog) ...group.parts]) {
        await start(tester, PartScreen(part, next: () {}), size: size);
        for (final example in part.cases) {
          tester
              .widget<LChip>(
                find
                    .byWidgetPredicate(
                      (w) => w is LChip && w.label == example.label,
                      skipOffstage: false,
                    )
                    .first,
              )
              .onChanged!(true);
          await settle(tester);
          final buttons = find.descendant(
            of: find.byType(ShrinkingHeader),
            matching: find.byType(LPressable),
          );
          expect(
            buttons.hitTestable().evaluate().length,
            // The buttons in the small picture of a screen are not for pressing.
            part.place == Place.screen ? 1 : buttons.evaluate().length,
            reason: '${part.name}, ${example.label}, $size',
          );
        }
      }
    }
    await finish(tester);
  });

  testWidgets('the whole screens have no dead button', (tester) async {
    for (final example in [
      mainScreen,
      detailScreen,
      formScreen,
      readingScreen,
    ]) {
      final screen = SampleApp(Values(frameOptions, example.changes));
      final pressed = await pressAll(
        tester,
        example.label,
        () => start(tester, screen),
      );
      expect(pressed, greaterThan(0), reason: example.label);
    }
    await finish(tester);
  });

  testWidgets('the invoice app has no dead button', (tester) async {
    final invoice = Book().unpaid[1];
    final screens = <String, Future<void> Function()>{
      'Invoices': () => start(tester, const HomeScreen()),
      'New': () async {
        await start(tester, const HomeScreen());
        await press(tester, 'New');
      },
      'Filter': () async {
        await start(tester, const HomeScreen());
        await press(tester, 'Filter');
      },
      'Clients': () async {
        await start(tester, const HomeScreen());
        await press(tester, 'Clients');
      },
      'Settings': () async {
        await start(tester, const HomeScreen());
        await press(tester, 'Settings');
      },
      'Invoice': () => start(tester, InvoiceScreen(invoice)),
      'More': () async {
        await start(tester, const HomeScreen());
        await press(tester, invoice.client);
        await press(tester, 'More');
      },
      'Pay now': () async {
        await start(tester, const HomeScreen());
        await press(tester, invoice.client);
        await press(tester, 'Pay now');
        await tester.pump(const Duration(seconds: 1));
      },
      'Client': () => start(tester, ClientScreen(invoice.client)),
      'New client': () => start(tester, const NewClientScreen()),
      'New invoice': () => start(tester, const NewInvoiceScreen()),
    };
    for (final MapEntry(key: where, value: open) in screens.entries) {
      expect(
        await pressAll(tester, where, open),
        greaterThan(0),
        reason: where,
      );
    }
    await finish(tester);
  });

  testWidgets('every icon says that it was copied', (tester) async {
    final copied = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') copied.add(call.arguments);
        return null;
      },
    );
    await start(tester, const IconsScreen(), size: const Size(430, 1400));
    await tester.tap(find.byType(LIconButton).first);
    await settle(tester);
    expect(find.text('Copied LIcons.alert'), findsOneWidget);
    expect(copied, [
      {'text': 'LIcons.alert'},
    ]);
  });

  testWidgets('says so when a browser refuses to copy', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => call.method == 'Clipboard.setData'
          ? throw PlatformException(code: 'copy_fail')
          : null,
    );
    await start(
      tester,
      PartScreen(catalog.first.parts.first),
      size: const Size(430, 3000),
    );
    await press(tester, 'Copy code');
    expect(find.text('Copied'), findsNothing);
    expect(
      find.text('This browser did not let the page copy the code.'),
      findsOneWidget,
    );
    await finish(tester);
  });

  testWidgets('a busy button never blocks the next case', (tester) async {
    final part = catalog[1].parts.first;
    await start(tester, PartScreen(part));
    await press(tester, 'Waiting');
    await tester.tap(find.widgetWithText(LButton, 'Send invoice'));
    await settle(tester);
    await press(tester, 'Delete');
    await tester.tap(find.widgetWithText(LButton, 'Delete invoice'));
    await settle(tester);
    expect(find.text('Called onPressed()'), findsOneWidget);
    await tester.tap(find.widgetWithText(LButton, 'Delete invoice'));
    await settle(tester);
    expect(find.text('Called onPressed(), 2 times'), findsOneWidget);
    await finish(tester);
  });
}
