import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luwes/luwes.dart';
import 'package:luwes_example/catalog/catalog_screen.dart';
import 'package:luwes_example/catalog/code_view.dart';
import 'package:luwes_example/catalog/icons_screen.dart';
import 'package:luwes_example/catalog/part.dart';
import 'package:luwes_example/catalog/part_screen.dart';
import 'package:luwes_example/home.dart';
import 'package:luwes_example/main.dart';
import 'package:luwes_example/settings.dart';

void main() {
  final parts = [for (final group in catalog) ...group.parts];

  /// Tall by default, so that the whole page is built.
  Future<void> start(
    WidgetTester tester,
    Widget home, {
    Settings settings = const Settings(),
    Size size = const Size(430, 5000),
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ExampleApp(settings: settings, home: home));
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> settle(WidgetTester tester, String reason) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull, reason: reason);
  }

  Finder named<T extends Widget>(String name, String Function(T) labelOf) =>
      find.byWidgetPredicate(
        (widget) => widget is T && labelOf(widget) == name,
      );

  test('every component is there once', () {
    final names = {for (final part in parts) part.name};
    expect(names, hasLength(parts.length));
    expect(names.difference({'LTheme'}), hasLength(29));
    for (final part in parts) {
      final options = {for (final option in part.options) option.name};
      expect(options, hasLength(part.options.length), reason: part.name);
      for (final example in part.cases) {
        expect(options, containsAll(example.changes.keys), reason: part.name);
      }
    }
  });

  for (final part in parts) {
    testWidgets('${part.name}: every case and option', (tester) async {
      await start(tester, PartScreen(part));
      String code() => tester.widget<CodeView>(find.byType(CodeView)).code;

      final codes = <String>{};
      for (final example in part.cases) {
        await tester.tap(
          named<LChip>(example.label, (chip) => chip.label).first,
        );
        await settle(tester, example.label);
        expect(find.text(example.when), findsOneWidget);
        codes.add(code());
      }
      expect(
        codes.first,
        contains(part.name.replaceFirst('LUndo', 'LUndo.show')),
      );

      for (final option in part.options) {
        final before = code();
        switch (option) {
          case Flag(:final name):
            final row = named<LSwitch>(name, (row) => row.label);
            await tester.tap(row);
            await settle(tester, name);
            expect(code(), isNot(before), reason: name);
            await tester.tap(row);
            await settle(tester, name);
            expect(code(), before, reason: name);
          case Pick(:final name, :final from):
            for (final each in [...from.skip(1), from.first]) {
              final group = named<LSegments<String>>(
                name,
                (group) => group.label ?? '',
              );
              await tester.tap(
                from.length <= 3
                    ? find.descendant(of: group, matching: find.text(each))
                    : named<LChip>(each, (chip) => chip.label).last,
              );
              await settle(tester, '$name $each');
            }
          case Amount(:final name, :final min, :final max):
            for (final value in [min, max]) {
              tester
                  .widget<LStepper>(named<LStepper>(name, (row) => row.label))
                  .onChanged!(value);
              await settle(tester, '$name $value');
            }
          case Words(:final name):
            for (final text in [
              '',
              "It's \$5, a much longer text than usual",
            ]) {
              await tester.enterText(
                find.descendant(
                  of: named<LField>(name, (field) => field.label),
                  matching: find.byType(EditableText),
                ),
                text,
              );
              await settle(tester, '$name "$text"');
            }
          case Note(:final name):
            expect(find.text(name), findsOneWidget);
        }
      }
    });
  }

  testWidgets('every component fits a small phone, in every mode', (
    tester,
  ) async {
    for (final settings in const [
      Settings(),
      Settings(hand: LHand.left, look: Look.nightMarket),
      Settings(walking: true),
    ]) {
      for (final part in parts) {
        await tester.pumpWidget(const SizedBox());
        await start(
          tester,
          PartScreen(part, next: () {}),
          settings: settings,
          size: const Size(360, 640),
        );
        expect(tester.takeException(), isNull, reason: part.name);
      }
    }
  });

  testWidgets('goes from the list to a component and on to the next', (
    tester,
  ) async {
    await start(tester, const CatalogScreen(), size: const Size(430, 932));
    await tester.tap(find.text('LScreen'));
    await tester.pumpAndSettle();
    expect(find.text(parts.first.about), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text(parts[1].about), findsOneWidget);
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(PartScreen), findsNothing);
    expect(find.byType(CatalogScreen), findsOneWidget);
  });

  testWidgets('opens the invoice app and comes back', (tester) async {
    await start(tester, const CatalogScreen(), size: const Size(430, 932));
    await tester.tap(find.text('Example app'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsNothing);
  });

  testWidgets('a live component and its options change together', (
    tester,
  ) async {
    await start(
      tester,
      PartScreen(parts.firstWhere((part) => part.name == 'LSwitch')),
    );
    final live = named<LSwitch>('Reminders', (row) => row.label);
    expect(tester.widget<LSwitch>(live).value, isTrue);
    await tester.tap(live);
    await tester.pumpAndSettle();
    expect(tester.widget<LSwitch>(live).value, isFalse);
    expect(
      tester.widget<CodeView>(find.byType(CodeView)).code,
      contains('value: false'),
    );
    expect(find.text('Your own mix of the options below.'), findsOneWidget);
  });

  testWidgets('shows every icon', (tester) async {
    await start(tester, const IconsScreen());
    expect(find.byType(LIconButton), findsNWidgets(LIcons.all.length));
    expect(tester.takeException(), isNull);
  });

  test('writes code like dart format does', () {
    expect(call('LChip', ["label: 'Paid'"]), "LChip(label: 'Paid')");
    expect(
      call('LButton', ["label: 'Send the invoice'", 'onPressed: open']),
      '''
LButton(
  label: 'Send the invoice',
  onPressed: open,
)''',
    );
    expect(quote(r"It's $5"), r"'It\'s \$5'");
    expect(arg('hint', null), isNull);
  });
}
