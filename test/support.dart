import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luwes/luwes.dart';

/// Shows [child] on a phone-sized screen, below a navigator and a [Luwes].
Future<void> show(
  WidgetTester tester,
  Widget child, {
  LHand hand = LHand.right,
  LDensity density = LDensity.regular,
  LTheme? theme,
  LStrings strings = const LStrings(),
  Size size = const Size(390, 844),
  Alignment? align = Alignment.center,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF1B2220),
      debugShowCheckedModeBanner: false,
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      builder: (context, navigator) => Luwes(
        theme: theme ?? LTheme.spice(),
        hand: hand,
        density: density,
        strings: strings,
        child: navigator!,
      ),
      home: Builder(
        builder: (context) => ColoredBox(
          color: Luwes.of(context).colors.surface,
          child: align == null ? child : Align(alignment: align, child: child),
        ),
      ),
    ),
  );
}

/// Records every vibration the test causes.
List<String> recordHaptics(WidgetTester tester) {
  final calls = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        calls.add('${call.arguments}');
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return calls;
}
