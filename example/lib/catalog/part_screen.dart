import 'package:flutter/widgets.dart';
import 'package:luwes/luwes.dart';

import '../settings.dart';
import 'code_view.dart';
import 'part.dart';
import 'shrinking_header.dart';
import 'whole_screen.dart';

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

  /// What the component did last, and how many times in a row.
  String? _said;
  int _times = 0;

  /// How often it did anything.
  int _count = 0;

  /// How many cases were opened. Each one starts with a new component, so that
  /// work in progress never blocks the next case.
  int _round = 0;

  final ScrollController _page = ScrollController();

  Values _of(Case example) => Values(_part.options, example.changes);

  void _set(String name, Object value) => setState(() {
    _values = _values.changed(name, value);
    _said = null;
  });

  void _tell(String what) {
    // An offer to undo can outlive this page.
    if (!mounted) return;
    setState(() {
      _times = what == _said ? _times + 1 : 1;
      _said = what;
      _count++;
    });
  }

  void _open(Case example) {
    setState(() {
      _values = _of(example);
      _said = null;
      _round++;
    });
    for (final MapEntry(key: name, value: field) in _texts.entries) {
      field.text = _values.text(name);
    }
    // All of the component is in sight there.
    _page.animateTo(
      0,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    for (final field in _texts.values) {
      field.dispose();
    }
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    final muted = theme.type.body.copyWith(color: theme.colors.inkMuted);
    final live = KeyedSubtree(
      key: ValueKey(_round),
      child: _part.show(context, _values.bound(_set, _tell)),
    );
    final example = _part.cases
        .where((example) => _of(example) == _values)
        .firstOrNull;
    final next = widget.next;
    final inDock = _part.place == Place.dock;
    // The keyboard leaves little room, so the other buttons wait.
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    final said = _said;

    return LScreen(
      title: _part.name,
      showBack: !typing,
      tools: [
        if (!typing)
          LTool(
            label: 'Look',
            icon: LIcons.settings,
            onPressed: () => showLook(context),
          ),
      ],
      primary: inDock
          ? live
          : typing || next == null
          ? null
          : LButton(label: 'Next', icon: LIcons.forward, onPressed: next),
      body: CustomScrollView(
        controller: _page,
        slivers: [
          ShrinkingHeader(
            child: _Stage(
              line: _part.place == Place.screen
                  ? null
                  : said == null
                  ? _Line(_part.idle(_values))
                  : _Line(
                      _times == 1 ? said : '$said, $_times times',
                      call: _count,
                    ),
              child: switch (_part.place) {
                Place.stage => live,
                Place.dock => Text(
                  'It is live at the bottom of this screen, where it belongs.',
                  textAlign: TextAlign.center,
                  style: muted,
                ),
                Place.screen => WholeScreen(name: _part.name, child: live),
              },
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              LSpace.s4,
              LSpace.s1,
              LSpace.s4,
              LSpace.s6,
            ),
            sliver: SliverList.list(
              children: [
                Semantics(
                  header: true,
                  child: Text('Cases', style: theme.type.label),
                ),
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
                Padding(
                  padding: const EdgeInsets.only(
                    top: LSpace.s1,
                    bottom: LSpace.s5,
                  ),
                  child: Text(
                    example?.when ?? 'Your own mix of the options below.',
                    style: muted,
                  ),
                ),
                _Section('About', [Text(_part.about, style: muted)]),
                if (_part.options.isNotEmpty)
                  _Section('Options', _options(muted)),
                _Section('Code', [CodeView(_part.code(_values))]),
                if (_part.why case final why?)
                  LNotice(title: 'Why it works this way', message: why),
                // The dock has no room for it beside a component.
                if (inDock && next != null)
                  Padding(
                    padding: const EdgeInsets.only(top: LSpace.s5),
                    child: LGroup(
                      children: [
                        LRow(
                          title: 'Next component',
                          chevron: true,
                          onPressed: next,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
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
class _Stage extends StatefulWidget {
  const _Stage({this.line, required this.child});

  final Widget? line;
  final Widget child;

  @override
  State<_Stage> createState() => _StageState();
}

class _StageState extends State<_Stage> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Luwes.of(context).colors;
    final corners = Luwes.cornersOf(context);
    return ColoredBox(
      // The page slides below it.
      color: colors.surface,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(LSpace.s4, 0, LSpace.s4, LSpace.s3),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: corners,
            border: Border.all(color: colors.line, width: 2),
          ),
          child: ClipRRect(
            borderRadius: corners,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ?widget.line,
                Flexible(
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(context)
                        .copyWith(scrollbars: false),
                    // Always visible, so that nothing below the edge is missed.
                    child: RawScrollbar(
                      controller: _scroll,
                      thumbVisibility: true,
                      thumbColor: colors.lineStrong,
                      thickness: 6,
                      radius: const Radius.circular(3),
                      mainAxisMargin: LSpace.s3,
                      crossAxisMargin: LSpace.s1,
                      child: SingleChildScrollView(
                        controller: _scroll,
                        padding: const EdgeInsets.all(LSpace.s4),
                        child: Center(heightFactor: 1, child: widget.child),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Says what the component called last. It lights up for a moment on every
/// call, so that no press goes unanswered.
class _Line extends StatelessWidget {
  const _Line(this.text, {this.call = 0});

  final String text;

  /// The number of the call, or 0 before the first one.
  final int call;

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    final colors = theme.colors;
    return TweenAnimationBuilder<double>(
      key: ValueKey(call),
      tween: Tween(begin: call == 0 ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 500),
      builder: (context, passed, _) => ColoredBox(
        color: passed < 1 ? colors.active : colors.surfaceSunken,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: LSpace.s4,
            vertical: LSpace.s2,
          ),
          child: Semantics(
            liveRegion: call > 0,
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.type.caption.copyWith(
                fontWeight: call > 0 ? FontWeight.w700 : null,
                color: passed < 1
                    ? colors.onActive
                    : call > 0
                    ? colors.ink
                    : colors.inkMuted,
              ),
            ),
          ),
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
