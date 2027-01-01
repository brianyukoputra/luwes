import 'package:flutter/widgets.dart';

import 'theme.dart';
import 'tokens.dart';
import 'undo.dart';

/// The hand that holds the phone.
///
/// Of the people Hoober (2013) saw using one hand, 67% tapped with the right
/// thumb and 33% with the left. Let people choose, and save their choice.
enum LHand {
  /// Controls sit on the left and rounder corners point left.
  left,

  /// Controls sit on the right and rounder corners point right.
  right,
}

/// How large touch targets are.
enum LDensity {
  /// 9.2 mm targets.
  regular,

  /// 14 mm targets, for apps used while walking.
  walking,
}

/// The few words components show on their own. Replace them to translate.
@immutable
class LStrings {
  /// Creates a set of words, in English by default.
  const LStrings({
    this.back = 'Back',
    this.cancel = 'Cancel',
    this.close = 'Close',
    this.decrease = 'Decrease',
    this.filter = 'Filter',
    this.hide = 'Hide',
    this.increase = 'Increase',
    this.looksRight = 'Looks right',
    this.search = 'Search',
    this.show = 'Show',
    this.undo = 'Undo',
  });

  /// Goes to the previous screen.
  final String back;

  /// Stops work or closes a question.
  final String cancel;

  /// Closes a menu or sheet.
  final String close;

  /// Lowers a number.
  final String decrease;

  /// Narrows a list.
  final String filter;

  /// Hides a password.
  final String hide;

  /// Raises a number.
  final String increase;

  /// Shown when a field that was wrong is fixed.
  final String looksRight;

  /// Finds something.
  final String search;

  /// Shows a password.
  final String show;

  /// Takes back the last action.
  final String undo;
}

/// Gives every component below it a theme, a hand and a density.
///
/// Put it above the navigator so sheets and new screens see it too:
///
/// ```dart
/// MaterialApp(
///   builder: (context, child) => Luwes(hand: savedHand, child: child!),
/// )
/// ```
///
/// Without a [Luwes] above them, components use Spice for the right hand and
/// follow the platform's light or dark setting.
class Luwes extends StatefulWidget {
  /// Creates a scope. A null [theme] follows the platform's brightness.
  const Luwes({
    super.key,
    this.theme,
    this.hand = LHand.right,
    this.density = LDensity.regular,
    this.strings = const LStrings(),
    required this.child,
  });

  /// Colors and text styles.
  final LTheme? theme;

  /// The hand that holds the phone.
  final LHand hand;

  /// How large touch targets are.
  final LDensity density;

  /// Words components show on their own.
  final LStrings strings;

  /// The app or the part of it that uses Luwes.
  final Widget child;

  static final LTheme _light = LTheme.spice(), _dark = LTheme.spiceDark();

  static LTheme _platform(BuildContext context) =>
      MediaQuery.maybePlatformBrightnessOf(context) == Brightness.dark
      ? _dark
      : _light;

  static _LuwesScope? _maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_LuwesScope>();

  /// The theme in effect at [context].
  static LTheme of(BuildContext context) =>
      _maybeOf(context)?.theme ?? _platform(context);

  /// The hand in effect at [context].
  static LHand handOf(BuildContext context) =>
      _maybeOf(context)?.hand ?? LHand.right;

  /// The density in effect at [context].
  static LDensity densityOf(BuildContext context) =>
      _maybeOf(context)?.density ?? LDensity.regular;

  /// The words in effect at [context].
  static LStrings stringsOf(BuildContext context) =>
      _maybeOf(context)?.strings ?? const LStrings();

  /// Where [LUndo] keeps its message, or null without a [Luwes].
  static LMessenger? messengerOf(BuildContext context) =>
      _maybeOf(context)?.messenger;

  /// The smallest height of a control at [context].
  static double targetOf(BuildContext context) => switch (densityOf(context)) {
    LDensity.regular => LTarget.base,
    LDensity.walking => LTarget.walking,
  };

  /// Corners for a control or card: regular on three sides, and rounder at the
  /// bottom on the side of the holding hand.
  static BorderRadius cornersOf(BuildContext context) {
    const regular = Radius.circular(LRadius.regular);
    const thumb = Radius.circular(LRadius.thumb);
    final right = handOf(context) == LHand.right;
    return BorderRadius.only(
      topLeft: regular,
      topRight: regular,
      bottomLeft: right ? regular : thumb,
      bottomRight: right ? thumb : regular,
    );
  }

  @override
  State<Luwes> createState() => _LuwesState();
}

class _LuwesState extends State<Luwes> with SingleTickerProviderStateMixin {
  late final LMessenger _messenger = LMessenger(this);

  @override
  void dispose() {
    _messenger.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _LuwesScope(
      theme: widget.theme ?? Luwes._platform(context),
      hand: widget.hand,
      density: widget.density,
      strings: widget.strings,
      messenger: _messenger,
      child: widget.child,
    );
  }
}

class _LuwesScope extends InheritedWidget {
  const _LuwesScope({
    required this.theme,
    required this.hand,
    required this.density,
    required this.strings,
    required this.messenger,
    required super.child,
  });

  final LTheme theme;
  final LHand hand;
  final LDensity density;
  final LStrings strings;
  final LMessenger messenger;

  @override
  bool updateShouldNotify(_LuwesScope old) =>
      theme != old.theme ||
      hand != old.hand ||
      density != old.density ||
      strings != old.strings;
}
