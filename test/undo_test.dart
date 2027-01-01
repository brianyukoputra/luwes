import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luwes/luwes.dart';

import 'support.dart';

void main() {
  late List<String> log;

  Widget screen({String title = 'Invoices'}) => LScreen(
    title: title,
    showBack: false,
    body: Builder(
      builder: (context) => Column(
        children: [
          for (final name in ['Lantern', 'Jasmine'])
            LButton(
              label: 'Delete $name',
              onPressed: () => LUndo.show(
                context,
                message: '$name invoice deleted',
                onUndo: () => log.add('undo $name'),
                onExpired: () => log.add('gone $name'),
              ),
            ),
        ],
      ),
    ),
    primary: LButton(label: 'New invoice', onPressed: () {}),
  );

  setUp(() => log = []);

  Future<void> delete(WidgetTester tester, String name) async {
    await tester.tap(find.text('Delete $name'));
    await tester.pump();
    await tester.pump(LTiming.enter);
  }

  testWidgets('sits above the dock and takes the action back', (tester) async {
    await show(tester, screen(), align: null);
    await delete(tester, 'Lantern');
    expect(find.text('Lantern invoice deleted'), findsOneWidget);
    expect(
      tester.getBottomLeft(find.text('Undo')).dy,
      lessThan(tester.getTopLeft(find.text('New invoice')).dy),
    );
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(log, ['undo Lantern']);
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('is there for 8 seconds, then the action is final', (
    tester,
  ) async {
    await show(tester, screen(), align: null);
    await delete(tester, 'Lantern');
    await tester.pump(const Duration(seconds: 7));
    expect(find.text('Undo'), findsOneWidget);
    expect(log, isEmpty);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsNothing);
    expect(log, ['gone Lantern']);
  });

  testWidgets('a second action makes the first one final', (tester) async {
    await show(tester, screen(), align: null);
    await delete(tester, 'Lantern');
    await delete(tester, 'Jasmine');
    await tester.pump(LTiming.enter);
    expect(log, ['gone Lantern']);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(log, ['gone Lantern', 'undo Jasmine']);
  });

  testWidgets('follows people back to the screen below', (tester) async {
    await show(tester, screen(title: 'List'), align: null);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(
      PageRouteBuilder<void>(pageBuilder: (_, _, _) => screen(title: 'Detail')),
    );
    await tester.pumpAndSettle();
    await delete(tester, 'Lantern');
    navigator.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Detail'), findsNothing);
    expect(find.text('Lantern invoice deleted'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(log, ['undo Lantern']);
  });

  testWidgets('less motion does not mean less time', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await show(tester, screen(), align: null);
    await delete(tester, 'Lantern');
    await tester.pump(const Duration(seconds: 7));
    expect(find.text('Undo'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  });

  testWidgets('waits for screen readers until it is closed', (tester) async {
    final handle = tester.ensureSemantics();
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await show(tester, screen(), align: null);
    await delete(tester, 'Lantern');
    await tester.pump(const Duration(minutes: 1));
    expect(find.text('Undo'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();
    expect(log, ['gone Lantern']);
    handle.dispose();
  });

  testWidgets('says what is missing without a Luwes', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox();
        },
      ),
    );
    expect(
      () => LUndo.show(context, message: '', onUndo: () {}),
      throwsA(
        isA<FlutterError>().having(
          (e) => e.toString(),
          'message',
          contains('needs a Luwes above the navigator'),
        ),
      ),
    );
  });
}
