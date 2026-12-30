import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luwes/luwes.dart';

void main() {
  test('the default themes are readable', () {
    expect(LTheme.contrastProblems(LColors.spice), isEmpty);
    expect(LTheme.contrastProblems(LColors.spiceDark), isEmpty);
  });

  test('contrast matches known values', () {
    const black = Color(0xFF000000), white = Color(0xFFFFFFFF);
    expect(LContrast.ratio(black, white), closeTo(21, 0.01));
    expect(LContrast.ratio(white, white), 1);
  });

  test('a hard to read pair is refused with its number', () {
    expect(
      () => LTheme.raw(
        colors: LColors.spice.copyWith(onAction: const Color(0xFF444444)),
      ),
      throwsA(
        isA<FlutterError>().having(
          (e) => e.toString(),
          'message',
          allOf(contains('onAction on action is'), contains('needs 4.5:1')),
        ),
      ),
    );
  });

  test('a brand gets readable text and borders from four colors', () {
    final random = Random(7);
    Color any() => Color(0xFF000000 | random.nextInt(0x1000000));
    var made = 0;
    while (made < 300) {
      final surface = any(), ink = any(), action = any(), active = any();
      if (LContrast.ratio(surface, ink) < 9) continue;
      // Fixed status colors only fit near-white and near-black grounds.
      final light = surface.computeLuminance();
      if (light > 0.02 && light < 0.85) continue;
      made++;
      LTheme(surface: surface, ink: ink, action: action, active: active);
    }
  });

  test("text on brand colors uses the brand's own ink where it can", () {
    const ink = Color(0xFF0C2A36), surface = Color(0xFFEEF5F7);
    final colors = LTheme(
      surface: surface,
      ink: ink,
      action: const Color(0xFF0B5A78),
      active: const Color(0xFFFF9C78),
    ).colors;
    expect(colors.onActive, ink);
    expect(colors.onAction, surface);
  });

  test('themes compare by value', () {
    expect(LTheme.spice(), LTheme.spice());
    expect(LTheme.spice(), isNot(LTheme.spiceDark()));
    expect(LTheme.spice(), isNot(LTheme.spice(haptics: false)));
  });
}
