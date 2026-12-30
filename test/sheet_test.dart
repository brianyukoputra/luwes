import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luwes/luwes.dart';

import 'support.dart';

void main() {
  /// A screen with one button that runs [open].
  Future<void> start(
    WidgetTester tester,
    void Function(BuildContext context) open, {
    LHand hand = LHand.right,
  }) async {
    await show(
      tester,
      Builder(
        builder: (context) =>
            LButton(label: 'Open', onPressed: () => open(context)),
      ),
      hand: hand,
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  group('showLSheet', () {
    testWidgets('has its title on top and its controls at the bottom', (
      tester,
    ) async {
      String? result;
      await start(tester, (context) async {
        result = await showLSheet<String>(
          context,
          title: 'Filter',
          builder: (_) => const Text('Choices'),
          primary: (context) => LButton(
            label: 'Apply',
            onPressed: () => Navigator.pop(context, 'applied'),
          ),
        );
      });
      double y(String text) => tester.getCenter(find.text(text)).dy;
      double x(String text) => tester.getCenter(find.text(text)).dx;
      expect(y('Filter'), lessThan(y('Choices')));
      expect(y('Choices'), lessThan(y('Apply')));
      expect(x('Close'), lessThan(x('Apply')));
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(result, 'applied');
    });

    testWidgets('mirrors for the left hand', (tester) async {
      await start(
        tester,
        (context) => showLSheet<void>(
          context,
          title: 'Filter',
          builder: (_) => const Text('Choices'),
          primary: (_) => LButton(label: 'Apply', onPressed: () {}),
        ),
        hand: LHand.left,
      );
      expect(
        tester.getCenter(find.text('Apply')).dx,
        lessThan(tester.getCenter(find.text('Close')).dx),
      );
    });

    testWidgets('closes by button, outside tap or a swipe down', (
      tester,
    ) async {
      final ways = <Future<void> Function()>[
        () => tester.tap(find.text('Close')),
        () => tester.tapAt(const Offset(195, 40)),
        () => tester.fling(find.text('Filter'), const Offset(0, 200), 1200),
      ];
      for (final close in ways) {
        await start(
          tester,
          (context) => showLSheet<void>(
            context,
            title: 'Filter',
            builder: (_) => const SizedBox(height: 200),
          ),
        );
        expect(find.text('Filter'), findsOneWidget);
        await close();
        await tester.pumpAndSettle();
        expect(find.text('Filter'), findsNothing);
      }
    });

    testWidgets('a short pull springs back', (tester) async {
      await start(
        tester,
        (context) => showLSheet<void>(
          context,
          title: 'Filter',
          builder: (_) => const SizedBox(height: 300),
        ),
      );
      final before = tester.getTopLeft(find.text('Filter'));
      await tester.drag(find.text('Filter'), const Offset(0, 60));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Filter')), before);
    });

    testWidgets('long content scrolls inside the screen', (tester) async {
      await start(
        tester,
        (context) => showLSheet<void>(
          context,
          title: 'Terms',
          builder: (_) => const SizedBox(height: 3000),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getTopLeft(find.text('Terms')).dy, greaterThan(40));
      expect(tester.getBottomLeft(find.text('Close')).dy, lessThan(844));
    });
  });

  group('showLConfirm', () {
    Future<List<bool>> ask(WidgetTester tester) async {
      final answers = <bool>[];
      await start(tester, (context) async {
        answers.add(
          await showLConfirm(
            context,
            title: r'Send $6,500?',
            consequence: 'The money leaves your account at once.',
            confirmLabel: 'Send money',
          ),
        );
      });
      return answers;
    }

    testWidgets('can only be confirmed after a moment', (tester) async {
      final answers = await ask(tester);
      await tester.tap(find.text('Send money'));
      await tester.pumpAndSettle();
      expect(answers, isEmpty);
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('Send money'));
      await tester.pumpAndSettle();
      expect(answers, [true]);
    });

    testWidgets('the safe answer is lower, and closing means no', (
      tester,
    ) async {
      var answers = await ask(tester);
      expect(
        tester.getCenter(find.text('Cancel')).dy,
        greaterThan(tester.getCenter(find.text('Send money')).dy),
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(answers, [false]);

      answers = await ask(tester);
      await tester.tapAt(const Offset(195, 40));
      await tester.pumpAndSettle();
      expect(answers, [false]);
    });
  });

  testWidgets('showLActions closes before it acts', (tester) async {
    var stillOpen = true;
    await start(
      tester,
      (context) => showLActions(
        context,
        title: 'Lantern Studio',
        actions: [
          LAction(
            label: 'Delete invoice',
            icon: LIcons.trash,
            danger: true,
            onPressed: () {},
          ),
          LAction(
            label: 'Copy link',
            icon: LIcons.copy,
            onPressed: () => stillOpen = Navigator.of(context).canPop(),
          ),
        ],
      ),
    );
    await tester.tap(find.text('Copy link'));
    await tester.pumpAndSettle();
    expect(stillOpen, isFalse);
    expect(find.text('Copy link'), findsNothing);
  });
}
