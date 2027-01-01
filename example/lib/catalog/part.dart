import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// One component in the catalog.
class Part {
  const Part({
    required this.name,
    required this.about,
    this.options = const [],
    required this.cases,
    required this.show,
    required this.code,
    this.why,
    this.place = Place.stage,
    this.idle = pressIt,
  });

  /// What it is called in code.
  final String name;

  /// What it is for, in one sentence.
  final String about;

  /// Everything that can be set on it.
  final List<Option> options;

  /// Common uses. The page opens with the first one.
  final List<Case> cases;

  /// Builds the live component.
  final Widget Function(BuildContext context, Values values) show;

  /// Writes the Dart code that makes the same thing.
  final String Function(Values values) code;

  /// The finding behind it, if there is one.
  final String? why;

  /// Where the live component stands on its page.
  final Place place;

  /// What the page says until the component calls something.
  final String Function(Values values) idle;
}

/// For components that are pressed or changed.
String pressIt(Values v) {
  for (final name in const ['onPressed', 'onChanged']) {
    if (v.off(name)) return 'Disabled, because $name is null.';
  }
  return 'Press it to see what it calls.';
}

/// For components without anything to press.
String onlyToRead(Values _) => 'Only to read. There is nothing to press.';

/// For components that only have a button with the option `action`.
String ifAction(Values v) => v.on('action') ? pressIt(v) : onlyToRead(v);

/// Where a live component stands on its page.
enum Place {
  /// At the top, in sight while the options change.
  stage,

  /// At the bottom, because that is where it belongs on a screen.
  dock,

  /// At the top as a small picture that opens at full size, because it is a
  /// whole screen.
  screen,
}

/// Components that belong together.
class PartGroup {
  const PartGroup(this.title, this.parts);

  final String title;
  final List<Part> parts;
}

/// A common use of a component: what it is called, when to use it, and the
/// options that make it.
class Case {
  const Case(this.label, this.when, [this.changes = const {}]);

  final String label;
  final String when;
  final Map<String, Object> changes;
}

/// One thing that can be set.
sealed class Option {
  const Option(this.name, this.about);

  /// The name of the parameter.
  final String name;
  final String about;
}

/// On or off.
final class Flag extends Option {
  const Flag(super.name, super.about, {this.start = false});

  final bool start;
}

/// One of a few. The first one is the default.
final class Pick extends Option {
  const Pick(super.name, super.about, this.from);

  final List<String> from;
}

/// A text. An empty one is left out of the code.
final class Words extends Option {
  const Words(super.name, super.about, [this.start = '']);

  final String start;
}

/// A whole number.
final class Amount extends Option {
  const Amount(
    super.name,
    super.about,
    this.start, {
    this.min = 0,
    required this.max,
    this.step = 1,
  });

  final int start;
  final int min;
  final int max;
  final int step;
}

/// Explained in the catalog, but only set in code.
final class Note extends Option {
  const Note(super.name, super.about);
}

/// What every option of a component is set to.
@immutable
class Values {
  /// The defaults of [options], with [changes] on top.
  Values(List<Option> options, [Map<String, Object> changes = const {}])
    : this._(
        {
          for (final option in options) option.name: ?_startOf(option),
          ...changes,
        },
        (_, _) {},
        (_) {},
      );

  const Values._(this._all, this._set, this.tell);

  static Object? _startOf(Option option) => switch (option) {
    Flag() => option.start,
    Pick() => option.from.first,
    Words() => option.start,
    Amount() => option.start,
    Note() => null,
  };

  final Map<String, Object> _all;
  final void Function(String name, Object value) _set;

  /// Says on the page what the component just did.
  final void Function(String what) tell;

  bool on(String name) => _all[name]! as bool;
  String text(String name) => _all[name]! as String;
  int number(String name) => _all[name]! as int;

  /// Whether a callback is set to null.
  bool off(String name) => _all[name] == false || _all[name] == 'null';

  /// The text, or null when it is empty.
  String? maybe(String name) => text(name).isEmpty ? null : text(name);

  /// The text as Dart code, or null when it is empty.
  String? quoted(String name) => maybe(name) == null ? null : quote(text(name));

  /// A callback that tells the page it was called, or null when it is off.
  VoidCallback? callback(String name) =>
      off(name) ? null : () => called('$name()');

  /// Tells the page that the component called [what], such as `onPressed()`.
  void called(String what) => tell('Called $what');

  /// Changes an option the way the component asked for with [call].
  void change(String name, Object value, {String call = 'onChanged'}) {
    _set(name, value);
    called('$call(${value is String ? quote(value) : value})');
  }

  Values changed(String name, Object value) =>
      Values._({..._all, name: value}, _set, tell);

  /// The same values, for a component that is live on a page.
  Values bound(
    void Function(String name, Object value) set,
    void Function(String what) tell,
  ) => Values._(_all, set, tell);

  @override
  bool operator ==(Object other) =>
      other is Values && mapEquals(_all, other._all);

  @override
  int get hashCode => Object.hashAllUnordered([
    for (final MapEntry(:key, :value) in _all.entries) Object.hash(key, value),
  ]);
}

/// A Dart string.
String quote(String text) =>
    "'${text.replaceAll(r'\', r'\\').replaceAll("'", r"\'").replaceAll(r'$', r'\$')}'";

/// `name: value`, or null to leave it out.
String? arg(String name, String? value) =>
    value == null ? null : '$name: $value';

/// Writes a call the way `dart format` does, but narrow enough for a phone.
String call(String name, List<String?> arguments, {bool list = false}) {
  final (open, close) = list ? ('[', ']') : ('(', ')');
  final given = [for (final argument in arguments) ?argument];
  final line = '$name$open${given.join(', ')}$close';
  if (line.length <= 38 && !line.contains('\n')) return line;
  final lines = [
    for (final argument in given) '  ${argument.replaceAll('\n', '\n  ')},\n',
  ];
  return '$name$open\n${lines.join()}$close';
}

/// Writes a list.
String items(List<String> each, {bool constant = false}) =>
    call(constant ? 'const ' : '', each, list: true);
