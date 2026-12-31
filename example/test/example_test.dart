import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luwes/luwes.dart';
import 'package:luwes_example/data.dart';
import 'package:luwes_example/home.dart';
import 'package:luwes_example/main.dart';
import 'package:luwes_example/settings.dart';

void main() {
  Future<void> start(
    WidgetTester tester, [
    Settings settings = const Settings(),
  ]) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(430, 932);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ExampleApp(settings: settings, home: const HomeScreen()),
    );
  }

  testWidgets('deletes an invoice and brings it back', (tester) async {
    await start(tester);
    expect(find.text(r'$18,450'), findsOneWidget);
    await tester.tap(find.text('Jasmine Clinic'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete invoice'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text(r'$14,200'), findsOneWidget);
    expect(find.text('Jasmine Clinic invoice deleted'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text(r'$18,450'), findsOneWidget);
  });

  testWidgets('adds a client once the form is right', (tester) async {
    await start(tester);
    await tester.tap(find.text('Clients'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New client'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save client'));
    await tester.pumpAndSettle();
    expect(find.text('Enter the client name'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).at(0), 'Aspen Bakery');
    await tester.enterText(find.byType(EditableText).at(1), '555 0134 567');
    await tester.pump();
    expect(find.text('Looks right'), findsNWidgets(2));
    await tester.tap(find.text('Save client'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.byType(LField), findsNothing);
    expect(find.text('Aspen Bakery'), findsOneWidget);
    expect(book.clients.first, 'Aspen Bakery');
  });

  testWidgets('every look and mode opens every screen', (tester) async {
    for (final look in Look.values) {
      for (final walking in [false, true]) {
        await tester.pumpWidget(const SizedBox());
        await start(tester, Settings(look: look, walking: walking));
        for (final tab in ['Clients', 'Settings', 'Invoices']) {
          await tester.tap(find.text(tab).last);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$look $tab');
        }
      }
    }
  });

  testWidgets('changing the hand moves the main button', (tester) async {
    await start(tester);
    expect(tester.getCenter(find.byType(LFan)).dx, greaterThan(215));
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Left'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Invoices'));
    await tester.pumpAndSettle();
    expect(tester.getCenter(find.byType(LFan)).dx, lessThan(215));
  });
}
