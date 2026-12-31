import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:luwes/luwes.dart';

import '../settings.dart';
import 'code_view.dart';
import 'part.dart';

/// One component: live at the top, then its cases, options and code.
class PartScreen extends StatefulWidget {
  const PartScreen(this.part, {super.key, this.next});

  final Part part;

  /// Opens the component after this one.
  final VoidCallback? next;

  @override
  State<PartScreen> createState() => _PartScreenState();
}

class _PartScreenState extends State<PartScreen> {
  Part get _part => widget.part;

  late Values _values = _of(_part.cases.first);

  late final Map<String, TextEditingController> _texts = {
    for (final option in _part.options)
      if (option is Words)
        option.name: TextEditingController(text: _values.text(option.name)),
  };

  Values _of(Case example) => Values(_part.options, example.changes);

  void _set(String name, Object value) =>
      setState(() => _values = _values.changed(name, value));

  void _open(Case example) {
    setState(() => _values = _of(example));
    for (final MapEntry(key: name, value: field) in _texts.entries) {
      field.text = _values.text(name);
    }
  }

  @override
  void dispose() {
    for (final field in _texts.values) {
      field.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    final muted = theme.type.body.copyWith(color: theme.colors.inkMuted);
    final live = _part.show(context, _values.bound(_set));
    final example = _part.cases
        .where((example) => _of(example).matches(_values))
        .firstOrNull;
    final code = _part.code(_values);
    final next = widget.next;

    return LScreen(
      title: _part.name,
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: LSpace.s3,
        children: [
          Text(_part.about, style: muted),
          _Stage(
            child: _part.inDock
                ? Text(
                    'It is live at the bottom of this screen, where it '
                    'belongs.',
                    textAlign: TextAlign.center,
                    style: muted,
                  )
                : live,
          ),
        ],
      ),
      tools: [
        LTool(
          label: 'Look',
          icon: LIcons.settings,
          onPressed: () => showLook(context),
        ),
      ],
      primary: _part.inDock
          ? live
          : next == null
          ? null
          : LButton(label: 'Next', icon: LIcons.forward, onPressed: next),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(LSpace.s4, 0, LSpace.s4, LSpace.s6),
        children: [
          _Section('Cases', [
            Wrap(
              spacing: LSpace.s2,
              children: [
                for (final each in _part.cases)
                  LChip(
                    label: each.label,
                    selected: each == example,
                    onChanged: (_) => _open(each),
                  ),
              ],
            ),
            Text(
              example?.when ?? 'Your own mix of the options below.',
              style: muted,
            ),
          ]),
          if (_part.options.isNotEmpty) _Section('Options', _options(muted)),
          _Section('Code', [CodeView(code)]),
          if (_part.why case final why?)
            LNotice(title: 'Why it works this way', message: why),
        ],
      ),
    );
  }

  List<Widget> _options(TextStyle muted) {
    final notes = _part.options.whereType<Note>();
    final rows = <Widget>[
      for (final option in _part.options)
        if (option is Flag)
          LSwitch(
            label: option.name,
            hint: option.about,
            value: _values.on(option.name),
            onChanged: (on) => _set(option.name, on),
          )
        else if (option is Amount)
          LStepper(
            label: option.name,
            hint: option.about,
            value: _values.number(option.name),
            min: option.min,
            max: option.max,
            step: option.step,
            onChanged: (value) => _set(option.name, value),
          ),
    ];
    return [
      for (final option in _part.options)
        if (option is Pick)
          _PickOne(
            option,
            value: _values.text(option.name),
            onChanged: (value) => _set(option.name, value),
          )
        else if (option is Words)
          LField(
            label: option.name,
            hint: option.about,
            controller: _texts[option.name],
            onChanged: (value) => _set(option.name, value),
          ),
      if (rows.isNotEmpty) LGroup(children: rows),
      if (notes.isNotEmpty)
        LGroup(
          note: 'These are only set in code.',
          children: [
            for (final note in notes)
              LRow(title: note.name, subtitle: note.about),
          ],
        ),
    ];
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.children);

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: LSpace.s6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: LSpace.s4,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: theme.type.heading.copyWith(color: theme.colors.ink),
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

/// Where the live component stands. It stays in sight while options change.
class _Stage extends StatelessWidget {
  const _Stage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final free = media.size.height - media.viewInsets.bottom;
    // The title and the dock keep their height on a small phone.
    final walking = Luwes.densityOf(context) == LDensity.walking;
    final most = math.min(free * 0.42, free - (walking ? 480 : 400));
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: Luwes.cornersOf(context),
        border: Border.all(color: Luwes.of(context).colors.line, width: 2),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: math.max(most, 96)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(LSpace.s4),
          child: Center(heightFactor: 1, child: child),
        ),
      ),
    );
  }
}

/// Side by side when there are few, otherwise in lines.
class _PickOne extends StatelessWidget {
  const _PickOne(this.option, {required this.value, required this.onChanged});

  final Pick option;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    final note = Text(
      option.about,
      style: theme.type.caption.copyWith(color: theme.colors.inkMuted),
    );
    if (option.from.length <= 3) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: LSpace.s2,
        children: [
          LSegments<String>(
            label: option.name,
            options: [for (final each in option.from) LOption(each, each)],
            value: value,
            onChanged: onChanged,
          ),
          note,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          option.name,
          style: theme.type.label.copyWith(color: theme.colors.ink),
        ),
        note,
        Wrap(
          spacing: LSpace.s2,
          children: [
            for (final each in option.from)
              LChip(
                label: each,
                selected: each == value,
                onChanged: (_) => onChanged(each),
              ),
          ],
        ),
      ],
    );
  }
}
