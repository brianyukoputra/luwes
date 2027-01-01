import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luwes/luwes.dart';

import 'support.dart';

void main() {
  bool visible(WidgetTester tester) =>
      tester.widget<Visibility>(find.byType(Visibility).first).visible;

  testWidgets('shows more the longer it takes', (tester) async {
    var cancelled = false;
    await show(
      tester,
      LProgress(
        label: 'Uploading 12 photos',
        value: 0.64,
        onCancel: () => cancelled = true,
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));
    expect(visible(tester), isFalse);

    await tester.pump(const Duration(milliseconds: 200));
    expect(visible(tester), isTrue);
    expect(find.text('64%'), findsNothing);
    expect(find.text('Cancel'), findsNothing);

    await tester.pump(const Duration(seconds: 9));
    await tester.pump();
    expect(find.text('64%'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    expect(cancelled, isTrue);
  });

  testWidgets('nothing jumps when the bar appears', (tester) async {
    await show(tester, const LProgress(label: 'Sending', value: 0.2));
    final before = tester.getSize(find.byType(LProgress));
    await tester.pump(const Duration(seconds: 2));
    expect(tester.getSize(find.byType(LProgress)), before);
  });

  testWidgets('the stripes hold still when people ask for less motion', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await show(tester, const LProgress(label: 'Sending'));
    await tester.pump(const Duration(seconds: 2));
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('is read with its percentage', (tester) async {
    final handle = tester.ensureSemantics();
    await show(tester, const LProgress(label: 'Sending', value: 0.5));
    await tester.pump(const Duration(seconds: 2));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Sending')),
      isSemantics(value: '50%'),
    );
    handle.dispose();
  });

  testWidgets('a loading list has the size of the real one', (tester) async {
    await show(tester, const LSkeleton(label: 'Loading invoices', rows: 3));
    expect(tester.getSize(find.byType(LSkeleton)).height, LTarget.edge * 3);
  });

  testWidgets('a loading list fits a narrow place', (tester) async {
    await show(
      tester,
      const LSkeleton(label: 'Loading invoices', rows: 2),
      size: const Size(200, 640),
    );
    expect(tester.takeException(), isNull);
  });
}
