import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The raw colors behind the default theme.
abstract final class LSpice {
  /// Ground of the light theme, text of the dark theme.
  static const Color coconut = Color(0xFFF4F6F4);

  /// Text of the light theme, cards of the dark theme.
  static const Color charcoal = Color(0xFF1B2220);

  /// The signature color, only for what is active now.
  static const Color turmeric = Color(0xFFF8B716);

  /// Focus and links.
  static const Color butterflyPea = Color(0xFF4A3FC0);

  /// Success.
  static const Color pandan = Color(0xFF1B7A50);

  /// Warnings.
  static const Color ginger = Color(0xFF935600);

  /// Errors and deleting.
  static const Color chili = Color(0xFFC2321F);
}

/// The color roles every component reads.
@immutable
class LColors {
  /// Creates a full set of roles. [LTheme] can derive most of them.
  const LColors({
    required this.surface,
    required this.surfaceRaised,
    required this.surfaceSunken,
    required this.ink,
    required this.inkMuted,
    required this.line,
    required this.lineStrong,
    required this.action,
    required this.onAction,
    required this.active,
    required this.onActive,
    required this.focus,
    required this.success,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.danger,
    required this.onDanger,
    required this.dangerSoft,
  });

  /// Spice on a light ground, the default.
  static const LColors spice = LColors(
    surface: LSpice.coconut,
    surfaceRaised: Color(0xFFFFFFFF),
    surfaceSunken: Color(0xFFE6EBE8),
    ink: LSpice.charcoal,
    inkMuted: Color(0xFF55605B),
    line: Color(0xFFD2D9D5),
    lineStrong: Color(0xFF76837D),
    action: LSpice.charcoal,
    onAction: LSpice.coconut,
    active: LSpice.turmeric,
    onActive: LSpice.charcoal,
    focus: LSpice.butterflyPea,
    success: LSpice.pandan,
    successSoft: Color(0xFFE2F2E9),
    warning: LSpice.ginger,
    warningSoft: Color(0xFFFBF0DF),
    danger: LSpice.chili,
    onDanger: Color(0xFFFFFFFF),
    dangerSoft: Color(0xFFFBEAE6),
  );

  /// Spice on a dark ground.
  static const LColors spiceDark = LColors(
    surface: Color(0xFF121715),
    surfaceRaised: LSpice.charcoal,
    surfaceSunken: Color(0xFF0B0F0D),
    ink: LSpice.coconut,
    inkMuted: Color(0xFFA8B3AE),
    line: Color(0xFF33403A),
    lineStrong: Color(0xFF7E8C86),
    action: LSpice.coconut,
    onAction: LSpice.charcoal,
    active: LSpice.turmeric,
    onActive: LSpice.charcoal,
    focus: Color(0xFFB0AAFF),
    success: Color(0xFF62D39C),
    successSoft: Color(0xFF12301F),
    warning: Color(0xFFFFB866),
    warningSoft: Color(0xFF33230F),
    danger: Color(0xFFFF8D77),
    onDanger: LSpice.charcoal,
    dangerSoft: Color(0xFF3A1A14),
  );

  /// Screen background.
  final Color surface;

  /// Cards, rows, fields and bars on [surface].
  final Color surfaceRaised;

  /// Parts that step back: progress tracks, inactive choices.
  final Color surfaceSunken;

  /// Main text on every surface.
  final Color ink;

  /// Supporting text on every surface.
  final Color inkMuted;

  /// Decorative dividers. Never the border of a control.
  final Color line;

  /// Borders of controls, at least 3:1 on every surface.
  final Color lineStrong;

  /// Fill of the primary button.
  final Color action;

  /// Text and icons on [action].
  final Color onAction;

  /// Fill of the active tab, choice or menu.
  final Color active;

  /// Text and icons on [active].
  final Color onActive;

  /// The focus ring.
  final Color focus;

  /// Success messages. Always with an icon or a word.
  final Color success;

  /// Background of a success message.
  final Color successSoft;

  /// Warnings. Always with an icon or a word.
  final Color warning;

  /// Background of a warning.
  final Color warningSoft;

  /// Errors and the fill of a delete button. Always with an icon or a word.
  final Color danger;

  /// Text and icons on [danger].
  final Color onDanger;

  /// Background of an error message.
  final Color dangerSoft;

  /// Every role in a fixed order, used for equality and interpolation.
  List<Color> get _all => [
    surface,
    surfaceRaised,
    surfaceSunken,
    ink,
    inkMuted,
    line,
    lineStrong,
    action,
    onAction,
    active,
    onActive,
    focus,
    success,
    successSoft,
    warning,
    warningSoft,
    danger,
    onDanger,
    dangerSoft,
  ];

  /// A copy with some roles replaced.
  LColors copyWith({
    Color? surface,
    Color? surfaceRaised,
    Color? surfaceSunken,
    Color? ink,
    Color? inkMuted,
    Color? line,
    Color? lineStrong,
    Color? action,
    Color? onAction,
    Color? active,
    Color? onActive,
    Color? focus,
    Color? success,
    Color? successSoft,
    Color? warning,
    Color? warningSoft,
    Color? danger,
    Color? onDanger,
    Color? dangerSoft,
  }) {
    return LColors(
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      surfaceSunken: surfaceSunken ?? this.surfaceSunken,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      line: line ?? this.line,
      lineStrong: lineStrong ?? this.lineStrong,
      action: action ?? this.action,
      onAction: onAction ?? this.onAction,
      active: active ?? this.active,
      onActive: onActive ?? this.onActive,
      focus: focus ?? this.focus,
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      warning: warning ?? this.warning,
      warningSoft: warningSoft ?? this.warningSoft,
      danger: danger ?? this.danger,
      onDanger: onDanger ?? this.onDanger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
    );
  }

  @override
  bool operator ==(Object other) {
    if (other is! LColors) return false;
    final a = _all, b = other._all;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(_all);
}

/// Contrast as WCAG 2 measures it.
abstract final class LContrast {
  /// Smallest ratio for text.
  static const double text = 4.5;

  /// Smallest ratio for borders, icons and focus rings.
  static const double shape = 3;

  /// The ratio between two opaque colors, from 1 to 21.
  static double ratio(Color a, Color b) {
    final x = a.computeLuminance(), y = b.computeLuminance();
    return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
  }

  /// The first candidate that is readable on [background], or the one that
  /// stands out most when none is.
  static Color readable(Color background, List<Color> candidates) {
    for (final color in candidates) {
      if (ratio(color, background) >= text) return color;
    }
    return candidates.reduce(
      (a, b) => ratio(a, background) >= ratio(b, background) ? a : b,
    );
  }

  /// Mixes [color] into [ground] as softly as possible while it still reaches
  /// [minimum] on every one of [grounds].
  static Color soften(
    Color color,
    Color ground, {
    required List<Color> grounds,
    required double minimum,
    double from = 0.3,
  }) {
    for (var amount = from; amount < 1; amount += 0.02) {
      final mixed = Color.lerp(ground, color, amount)!;
      if (grounds.every((g) => ratio(mixed, g) >= minimum)) return mixed;
    }
    return color;
  }
}
