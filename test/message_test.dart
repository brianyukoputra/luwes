import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luwes/luwes.dart';

import 'support.dart';

void main() {
  for (final (name, theme) in [
    ('light', LTheme.spice()),
    ('dark', LTheme.spiceDark()),
  ]) {
    testWidgets('every tone is readable, $name', (tester) async {
      final handle = tester.ensureSemantics();
      await show(
        tester,
        theme: theme,
        SingleChildScrollView(
          child: Column(
            children: [
              for (final tone in LTone.values) ...[
                LBadge(tone.name, tone: tone),
                LNotice(title: 'Title', message: 'What to do', tone: tone),
              ],
            ],
          ),
        ),
      );
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  }

  testWidgets('every tone but neutral also has an icon', (tester) async {
    for (final tone in LTone.values) {
      await show(tester, LBadge('State', tone: tone));
      expect(
        find.byType(LIcon),
        tone == LTone.neutral ? findsNothing : findsOneWidget,
      );
    }
  });

  testWidgets('an empty state offers a way to begin', (tester) async {
    var started = false;
    await show(
      tester,
      LEmpty(
        icon: LIcons.receipt,
        title: 'No invoices yet',
        message: 'Invoices you send will be listed here.',
        action: LButton(label: 'New invoice', onPressed: () => started = true),
      ),
    );
    await tester.tap(find.text('New invoice'));
    await tester.pumpAndSettle();
    expect(started, isTrue);
  });
}
