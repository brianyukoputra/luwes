import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:luwes/luwes.dart';

import 'part.dart';

/// Places for a navigation: the word, the icon and its name in code.
const places = [
  ('Invoices', LIcons.receipt, 'receipt'),
  ('Clients', LIcons.person, 'person'),
  ('Calendar', LIcons.calendar, 'calendar'),
  ('Reports', LIcons.chart, 'chart'),
  ('Settings', LIcons.settings, 'settings'),
];

/// What can be set on a screen of the [SampleApp].
const frameOptions = [
  Words('title', 'What the screen is about', 'Invoices'),
  Words('status', 'A short note on the far side of the bar'),
  Flag('header', 'More to read under the title', start: true),
  Amount('tools', 'Up to two small actions', 2, max: 2),
  Flag('primary', 'The main action, closest to the thumb', start: true),
  Flag('bar', 'The main navigation', start: true),
  Flag(
    'showBack',
    'Adds Back when there is a screen to go back to',
    start: true,
  ),
  Pick('body', 'The content. It scrolls between the title and the dock', [
    'list',
    'details',
    'fields',
    'text',
  ]),
];

const mainScreen = Case('Main screen', 'One of the places in the navigation.');

const detailScreen = Case(
  'Detail',
  'Opened from a list. Back sits near the thumb.',
  {'title': 'Jasmine Clinic', 'tools': 1, 'bar': false, 'body': 'details'},
);

const formScreen = Case(
  'Form',
  'One thing to finish, so there is no navigation.',
  {
    'title': 'New client',
    'header': false,
    'tools': 0,
    'bar': false,
    'body': 'fields',
  },
);

const readingScreen = Case('Reading', 'Only text, so Back is all it needs.', {
  'title': 'Terms',
  'header': false,
  'tools': 0,
  'primary': false,
  'bar': false,
  'body': 'text',
});

/// The client, a note and the amount.
typedef _Invoice = (String, String, String);

const _invoices = <_Invoice>[
  ('Lantern Studio', 'Due tomorrow', r'$6,500'),
  ('Jasmine Clinic', 'Due January 12', r'$4,250'),
  ('Daylight Store', 'Seen 2 days ago', r'$3,900'),
  ('Harbor Library', 'Sent yesterday', r'$2,300'),
  ('Copper Garage', 'Sent 3 days ago', r'$1,500'),
];

const _terms = [
  'You agree to pay each invoice before its due date. We send a reminder three '
      'days earlier.',
  'If an amount looks wrong, tell us within 14 days. We check it and answer '
      'within two days.',
  'You can stop at any time. Invoices you already received stay valid.',
];

/// A small app where every button works. It opens with the screen that the
/// values describe, and starts again when they change.
class SampleApp extends StatefulWidget {
  SampleApp(this.values) : super(key: ValueKey(values));

  final Values values;

  @override
  State<SampleApp> createState() => _SampleAppState();
}

class _SampleAppState extends State<SampleApp> {
  final ValueNotifier<List<_Invoice>> _book = ValueNotifier(_invoices);

  @override
  void dispose() {
    _book.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Navigator(
    onGenerateInitialRoutes: (_, _) => [
      // Without the navigation it was opened from another screen.
      if (!widget.values.on('bar')) _screen(Values(frameOptions), _book),
      _screen(widget.values, _book),
    ],
  );
}

Route<void> _screen(Values values, ValueNotifier<List<_Invoice>> book) =>
    LPageRoute(builder: (_) => _SampleScreen(values, book));

class _SampleScreen extends StatefulWidget {
  const _SampleScreen(this.values, this.book);

  final Values values;
  final ValueNotifier<List<_Invoice>> book;

  @override
  State<_SampleScreen> createState() => _SampleScreenState();
}

class _SampleScreenState extends State<_SampleScreen> {
  final TextEditingController _name = TextEditingController();
  int _place = 0;
  bool _due = false, _searching = false, _starred = false, _large = false;
  String _wanted = '';

  String get _body => widget.values.text('body');

  /// The invoice this screen is about, if it is about one.
  _Invoice get _invoice => widget.book.value.firstWhere(
    (invoice) => invoice.$1 == widget.values.text('title'),
    orElse: () => _invoices[1],
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _open(Case next, [String? title]) {
    final values = Values(frameOptions, {...next.changes, 'title': ?title});
    Navigator.of(context).push(_screen(values, widget.book));
  }

  Future<void> _save() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    widget.book.value = [
      (_name.text.trim(), 'New', r'$0'),
      ...widget.book.value,
    ];
    await Navigator.of(context).maybePop();
  }

  List<LTool> get _tools => _body == 'list'
      ? [
          LTool.filter(onPressed: () => setState(() => _due = !_due)),
          LTool.search(
            onPressed: () => setState(() {
              _searching = !_searching;
              _wanted = '';
            }),
          ),
        ]
      : [
          LTool(
            label: _starred ? 'Starred' : 'Star',
            icon: LIcons.star,
            onPressed: () => setState(() => _starred = !_starred),
          ),
          LTool(
            label: _large ? 'Smaller' : 'Larger',
            icon: _large ? LIcons.minus : LIcons.plus,
            onPressed: () => setState(() => _large = !_large),
          ),
        ];

  Widget _primary(FutureOr<void> Function() submit) => switch (_body) {
    'list' => LButton(
      label: 'New',
      icon: LIcons.plus,
      onPressed: () => _open(formScreen),
    ),
    'details' => LButton(
      label: 'Remind',
      icon: LIcons.bell,
      busyLabel: 'Sending',
      doneLabel: 'Sent',
      onPressed: () => Future<void>.delayed(const Duration(seconds: 2)),
    ),
    'fields' => LButton(
      label: 'Save client',
      doneLabel: 'Saved',
      onPressed: submit,
    ),
    _ => LButton(label: 'Agree', doneLabel: 'Agreed', onPressed: () async {}),
  };

  Widget _header(LTheme theme) => switch (_body) {
    'list' => Text(
      r'$18,450',
      style: theme.type.figure.copyWith(color: theme.colors.ink),
    ),
    'details' => Text(
      _invoice.$3,
      style: theme.type.figure.copyWith(color: theme.colors.ink),
    ),
    _ => Text(
      'Takes less than a minute.',
      style: theme.type.body.copyWith(color: theme.colors.inkMuted),
    ),
  };

  List<Widget> _list(List<_Invoice> all) {
    final found = [
      for (final invoice in all)
        if ((!_due || invoice.$2.startsWith('Due')) &&
            invoice.$1.toLowerCase().contains(_wanted))
          invoice,
    ];
    return [
      if (_searching)
        LField(
          label: 'Client name',
          autofocus: true,
          onChanged: (text) =>
              setState(() => _wanted = text.trim().toLowerCase()),
        ),
      if (found.isEmpty)
        const LEmpty(
          icon: LIcons.search,
          title: 'Nothing found',
          message: 'No client is called that.',
        )
      else
        LGroup(
          title: _due ? 'Due soon' : null,
          children: [
            for (final (client, note, amount) in found)
              LRow(
                title: client,
                subtitle: note,
                value: amount,
                onPressed: () => _open(detailScreen, client),
              ),
          ],
        ),
    ];
  }

  List<Widget> _content(LTheme theme) => switch (_body) {
    'details' => [
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: LBadge(_invoice.$2, tone: LTone.warning),
      ),
      const LGroup(
        title: 'Work',
        children: [
          LRow(title: 'Design', subtitle: '32 hours'),
          LRow(title: 'Photos', subtitle: '1 day'),
        ],
      ),
    ],
    'fields' => [
      LField(
        label: 'Client name',
        controller: _name,
        validate: (value) =>
            value.trim().isEmpty ? 'Enter the client name' : null,
      ),
      LField(label: 'Note', hint: 'Only you can see this', lines: 3),
    ],
    _ => [for (final text in _terms) Text(text, style: theme.type.reading)],
  };

  @override
  Widget build(BuildContext context) {
    final v = widget.values;
    final theme = Luwes.of(context);
    final (place, icon, _) = places[_place];
    final here = _place == 0;
    return LForm(
      onSubmit: _save,
      builder: (context, submit) => LScreen(
        title: here ? v.text('title') : place,
        header: here && v.on('header') ? _header(theme) : null,
        tools: here ? _tools.sublist(0, v.number('tools')) : const [],
        primary: v.on('primary') ? _primary(submit) : null,
        bar: v.on('bar')
            ? LBar(
                items: [
                  for (final (label, icon, _) in places.take(3))
                    LBarItem(label, icon),
                ],
                current: _place,
                onSelect: (index) => setState(() => _place = index),
              )
            : null,
        status: v.maybe('status'),
        showBack: v.on('showBack'),
        body: here
            ? ValueListenableBuilder(
                valueListenable: widget.book,
                builder: (context, all, _) => MediaQuery.withClampedTextScaling(
                  minScaleFactor: _large ? 1.3 : 0,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: LSpace.s4),
                    children: [
                      for (final child
                          in _body == 'list' ? _list(all) : _content(theme))
                        Padding(
                          padding: const EdgeInsets.only(bottom: LSpace.s4),
                          child: child,
                        ),
                    ],
                  ),
                ),
              )
            : LEmpty(
                icon: icon,
                title: 'Nothing here yet',
                message: 'This sample only has invoices.',
              ),
      ),
    );
  }
}
