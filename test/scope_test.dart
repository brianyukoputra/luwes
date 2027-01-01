import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luwes/luwes.dart';

import 'support.dart';

void main() {
  Future<BuildContext> contextWith(
    WidgetTester tester, {
    LHand hand = LHand.right,
    LDensity density = LDensity.regular,
  }) async {
    await show(tester, const SizedBox(), hand: hand, density: density);
    return tester.element(find.byType(SizedBox).first);
  }

  testWidgets('the rounder corner is on the side of the hand', (tester) async {
    const thumb = Radius.circular(LRadius.thumb);
    const regular = Radius.circular(LRadius.regular);
    var corners = Luwes.cornersOf(await contextWith(tester));
    expect(corners.bottomRight, thumb);
    expect(corners.bottomLeft, regular);
    corners = Luwes.cornersOf(await contextWith(tester, hand: LHand.left));
    expect(corners.bottomLeft, thumb);
    expect(corners.bottomRight, regular);
  });

  testWidgets('walking density uses 14 mm targets', (tester) async {
    expect(Luwes.targetOf(await contextWith(tester)), LTarget.base);
    final walking = await contextWith(tester, density: LDensity.walking);
    expect(Luwes.targetOf(walking), LTarget.walking);
  });

  testWidgets('without a scope, colors follow the platform', (tester) async {
    late LTheme theme;
    Widget app(Brightness brightness) => MediaQuery(
      data: MediaQueryData(platformBrightness: brightness),
      child: Builder(
        builder: (context) {
          theme = Luwes.of(context);
          return const SizedBox();
        },
      ),
    );
    await tester.pumpWidget(app(Brightness.light));
    expect(theme.colors, LColors.spice);
    await tester.pumpWidget(app(Brightness.dark));
    expect(theme.colors, LColors.spiceDark);
  });
}
