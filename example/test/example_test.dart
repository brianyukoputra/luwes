import 'package:flutter/services.dart';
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
    book = Book();
    await tester.pumpWidget(
      ExampleApp(settings: settings, home: const HomeScreen()),
    );
  }

  Future<void> press(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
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

  testWidgets('adds an invoice from the fan', (tester) async {
    await start(tester);
    await press(tester, 'New');
    await press(tester, 'Invoice');
    await press(tester, 'Save invoice');
    expect(find.text('Enter the client name'), findsOneWidget);
    expect(find.text('Enter a whole number, such as 1500'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).at(0), 'Aspen Bakery');
    await tester.enterText(find.byType(EditableText).at(1), '550');
    await press(tester, 'Save invoice');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text(r'$19,000'), findsOneWidget);
    expect(find.text('Aspen Bakery'), findsOneWidget);
    expect(find.text('Due in 14 days'), findsOneWidget);
    expect(book.clients, contains('Aspen Bakery'));
  });

  testWidgets('pays an invoice only after a yes', (tester) async {
    await start(tester);
    await press(tester, 'Jasmine Clinic');
    await press(tester, 'Pay now');
    await press(tester, 'Cancel');
    expect(book.unpaid, hasLength(5));
    await press(tester, 'Pay now');
    await tester.pump(const Duration(seconds: 1));
    await press(tester, r'Pay $4,250');
    expect(book.unpaid, hasLength(4));
    expect(find.text(r'$14,200'), findsOneWidget);
  });

  testWidgets('opens a client with every invoice', (tester) async {
    await start(tester);
    await press(tester, 'Clients');
    await press(tester, 'Lantern Studio');
    expect(find.text(r'$6,500'), findsOneWidget);
    expect(find.text(r'$5,000'), findsOneWidget);
    await press(tester, 'New invoice');
    expect(find.text('Lantern Studio'), findsOneWidget);
  });

  testWidgets('says that the link is copied', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (_) async => null,
    );
    await start(tester);
    await press(tester, 'Jasmine Clinic');
    await press(tester, 'More');
    await press(tester, 'Copy link');
    expect(find.text('The link is copied.'), findsOneWidget);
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
