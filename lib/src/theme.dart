import 'package:flutter/widgets.dart';

import 'colors.dart';
import 'type.dart';

/// Colors and text styles for every component.
///
/// In debug mode a theme refuses color pairs that are hard to read, and names
/// each pair with its measured contrast.
@immutable
class LTheme {
  /// Builds a theme from a brand's own colors.
  ///
  /// Only four colors are needed. Everything else is derived from them so that
  /// text keeps 4.5:1 and borders keep 3:1. Pass [onAction] or [onActive] to
  /// choose the text on those colors yourself.
  factory LTheme({
    required Color surface,
    required Color ink,
    required Color action,
    required Color active,
    Color? onAction,
    Color? onActive,
    LType? type,
    bool haptics = true,
  }) {
    const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
    final dark = surface.computeLuminance() < ink.computeLuminance();
    final base = dark ? LColors.spiceDark : LColors.spice;
    final raised = dark ? Color.lerp(surface, ink, 0.07)! : white;
    final sunken = dark
        ? Color.lerp(surface, black, 0.4)!
        : Color.lerp(surface, ink, 0.07)!;
    final grounds = [surface, raised, sunken];
    return LTheme.raw(
      colors: base.copyWith(
        surface: surface,
        surfaceRaised: raised,
        surfaceSunken: sunken,
        ink: ink,
        inkMuted: LContrast.soften(
          ink,
          surface,
          grounds: grounds,
          minimum: 5,
          from: 0.5,
        ),
        line: Color.lerp(surface, ink, 0.16),
        lineStrong: LContrast.soften(
          ink,
          surface,
          grounds: grounds,
          minimum: LContrast.shape,
        ),
        action: action,
        onAction:
            onAction ??
            LContrast.readable(action, [surface, ink, white, black]),
        active: active,
        onActive:
            onActive ??
            LContrast.readable(active, [ink, surface, white, black]),
        focus: grounds.every((g) => LContrast.ratio(base.focus, g) >= 3)
            ? base.focus
            : ink,
      ),
      type: type,
      haptics: haptics,
    );
  }

  /// Uses a full set of colors as given.
  LTheme.raw({required this.colors, LType? type, this.haptics = true})
    : type = type ?? LType(),
      assert(_checkContrast(colors));

  /// The default light theme.
  factory LTheme.spice({LType? type, bool haptics = true}) =>
      LTheme.raw(colors: LColors.spice, type: type, haptics: haptics);

  /// The default dark theme.
  factory LTheme.spiceDark({LType? type, bool haptics = true}) =>
      LTheme.raw(colors: LColors.spiceDark, type: type, haptics: haptics);

  /// The color roles.
  final LColors colors;

  /// The text styles.
  final LType type;

  /// Whether controls vibrate once when a press is accepted.
  ///
  /// Hoggan, Brewster & Johnston (2008),
  /// https://doi.org/10.1145/1357054.1357300
  final bool haptics;

  /// The pairs that must stay readable, with the ones that fail described.
  static List<String> contrastProblems(LColors c) {
    final surfaces = {
      'surface': c.surface,
      'surfaceRaised': c.surfaceRaised,
      'surfaceSunken': c.surfaceSunken,
    };
    final problems = <String>[];
    void check(String a, Color x, String b, Color y, double minimum) {
      final ratio = LContrast.ratio(x, y);
      if (ratio < minimum) {
        problems.add(
          '$a on $b is ${ratio.toStringAsFixed(2)}:1, '
          'needs $minimum:1',
        );
      }
    }

    surfaces.forEach((name, color) {
      check('ink', c.ink, name, color, LContrast.text);
      check('inkMuted', c.inkMuted, name, color, LContrast.text);
      check('lineStrong', c.lineStrong, name, color, LContrast.shape);
      check('focus', c.focus, name, color, LContrast.shape);
    });
    check('onAction', c.onAction, 'action', c.action, LContrast.text);
    check('onActive', c.onActive, 'active', c.active, LContrast.text);
    check('onDanger', c.onDanger, 'danger', c.danger, LContrast.text);
    check('success', c.success, 'successSoft', c.successSoft, LContrast.text);
    check('warning', c.warning, 'warningSoft', c.warningSoft, LContrast.text);
    check('danger', c.danger, 'dangerSoft', c.dangerSoft, LContrast.text);
    check('danger', c.danger, 'surface', c.surface, LContrast.text);
    return problems;
  }

  static bool _checkContrast(LColors colors) {
    final problems = contrastProblems(colors);
    if (problems.isEmpty) return true;
    throw FlutterError.fromParts([
      ErrorSummary('These theme colors are hard to read together.'),
      for (final problem in problems) ErrorDescription(problem),
      ErrorHint('Darken or lighten one color of each pair.'),
    ]);
  }

  @override
  bool operator ==(Object other) =>
      other is LTheme &&
      other.colors == colors &&
      other.type == type &&
      other.haptics == haptics;

  @override
  int get hashCode => Object.hash(colors, type, haptics);
}
