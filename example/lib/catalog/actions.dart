import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:luwes/luwes.dart';

import 'part.dart';

const _choices = [
  ('Invoice', LIcons.receipt, 'receipt'),
  ('Proposal', LIcons.tag, 'tag'),
  ('Client', LIcons.person, 'person'),
  ('Photo', LIcons.camera, 'camera'),
];

const _actions = [
  ('Delete invoice', LIcons.trash, 'trash', 'remove'),
  ('Share', LIcons.share, 'share', 'share'),
  ('Mark as paid', LIcons.check, 'check', 'markPaid'),
  ('Copy link', LIcons.copy, 'copy', 'copyLink'),
  ('Edit', LIcons.edit, 'edit', 'edit'),
];

final actionParts = PartGroup('Actions', [
  Part(
    name: 'LButton',
    about: 'Starts something, answers at once and shows its own progress.',
    options: const [
      Pick('constructor', 'Main, second, destructive, or on a dark bar', [
        'LButton',
        '.quiet',
        '.danger',
        '.active',
      ]),
      Words('label', 'A verb with its object', 'Send invoice'),
      Pick(
        'onPressed',
        'Return a future to show progress. Null disables the button',
        ['plain', 'future', 'null'],
      ),
      Words('busyLabel', 'Replaces the label after a second of work'),
      Words('doneLabel', 'Shows for a moment when the work is done'),
      Flag('icon', 'Before the label, often one of LIcons', start: true),
      Flag('progress', 'Fills the button as far as the work is'),
      Flag('expand', 'Fills the width it is given'),
      Note('focusNode', 'Controls keyboard focus.'),
      Note('autofocus', 'Whether it takes focus when it first appears.'),
    ],
    cases: const [
      Case('Main action', 'One per screen.'),
      Case('Second action', 'Beside the main one.', {
        'constructor': '.quiet',
        'label': 'Save draft',
        'icon': false,
      }),
      Case('Delete', 'Keep it away from the main action.', {
        'constructor': '.danger',
        'label': 'Delete invoice',
      }),
      Case('Waiting', 'Press it: after a second it says what it is doing.', {
        'onPressed': 'future',
        'busyLabel': 'Sending',
        'doneLabel': 'Sent',
      }),
      Case('Known progress', 'Press it: the fill shows how far it is.', {
        'label': 'Upload photos',
        'onPressed': 'future',
        'busyLabel': 'Uploading',
        'doneLabel': 'Uploaded',
        'progress': true,
      }),
      Case('Not ready', 'Visible, but something is still missing.', {
        'onPressed': 'null',
      }),
      Case('Full width', 'In a sheet or a narrow column.', {'expand': true}),
      Case('On a dark bar', 'The one thing to do there.', {
        'constructor': '.active',
        'label': 'Undo',
      }),
    ],
    show: (context, v) => _LiveButton(v),
    code: (v) => call(
      v.text('constructor') == 'LButton'
          ? 'LButton'
          : 'LButton${v.text('constructor')}',
      [
        arg('label', quote(v.text('label'))),
        if (v.on('icon')) 'icon: LIcons.${_iconOf(v).$2}',
        arg('busyLabel', v.quoted('busyLabel')),
        arg('doneLabel', v.quoted('doneLabel')),
        if (v.on('progress')) 'progress: progress',
        if (v.on('expand')) 'expand: true',
        'onPressed: ${switch (v.text('onPressed')) {
          'future' => '() => api.send(invoice)',
          'null' => 'null',
          _ => 'open',
        }}',
      ],
    ),
    why:
        'A button feels clearly worse once its visible answer slips from 100 '
        'to 150 milliseconds. Kaaresoja, Brewster & Lantz, 2014.',
  ),
  Part(
    name: 'LIconButton',
    about: 'Only an icon, for places too tight for a word.',
    options: const [
      Pick('icon', 'Often one of LIcons', ['edit', 'close', 'more', 'trash']),
      Words('label', 'Required, because screen readers read it', 'Edit client'),
      Flag('danger', 'Whether it deletes something'),
      Flag('onPressed', 'Called on a press. Null disables it', start: true),
      Note('color', 'Color of the icon on a background of its own.'),
      Note('focusNode', 'Controls keyboard focus.'),
    ],
    cases: const [
      Case('In a row', 'At the end of a line in a list.'),
      Case('Delete', 'Red, so that it is not pressed by accident.', {
        'icon': 'trash',
        'label': 'Delete client',
        'danger': true,
      }),
      Case('Not now', 'Visible, but there is nothing to do yet.', {
        'onPressed': false,
      }),
    ],
    show: (context, v) => LIconButton(
      icon: LIcons.all[v.text('icon')]!,
      label: v.text('label'),
      danger: v.on('danger'),
      onPressed: v.callback('onPressed'),
    ),
    code: (v) => call('LIconButton', [
      'icon: LIcons.${v.text('icon')}',
      arg('label', quote(v.text('label'))),
      if (v.on('danger')) 'danger: true',
      'onPressed: ${v.on('onPressed') ? 'edit' : 'null'}',
    ]),
    why:
        'Prefer LButton. Icons without words do much worse the first time '
        'people see them. Wiedenbeck, 1999.',
  ),
  Part(
    name: 'LFan',
    about: 'Opens two to four choices around the thumb.',
    place: Place.dock,
    options: const [
      Words('label', 'What the button does', 'New'),
      Amount(
        'items',
        'Two to four choices, most used first',
        3,
        min: 2,
        max: 4,
      ),
      Note('icon', 'Before the label. A plus if you leave it out.'),
      Note('LFanItem.onPressed', 'Called after the fan has closed.'),
    ],
    cases: const [
      Case('Make something new', 'Press New, then a choice.'),
      Case('Two choices', 'The fewest it takes.', {'items': 2}),
      Case('Four choices', 'For more than four, use showLActions.', {
        'items': 4,
      }),
      Case('Add to a message', 'The same thing with another word.', {
        'label': 'Attach',
      }),
    ],
    show: (context, v) => LFan(
      label: v.text('label'),
      items: [
        for (final (label, icon, _) in _choices.take(v.number('items')))
          LFanItem(
            label,
            icon,
            onPressed: () => v.called('onPressed() of $label'),
          ),
      ],
    ),
    code: (v) => call('LFan', [
      arg('label', quote(v.text('label'))),
      'items: ${items([
        for (final (label, _, icon) in _choices.take(v.number('items'))) call('LFanItem', ["'$label'", 'LIcons.$icon', 'onPressed: create']),
      ])}',
    ]),
    why:
        'On computers, round menus were faster and caused fewer errors than '
        'lists. This has not been tested on phones. Callahan et al., 1988.',
  ),
  Part(
    name: 'showLActions',
    about: 'Lists what can be done with one item.',
    options: const [
      Words('title', 'The item it is about', r'Jasmine Clinic, $4,250'),
      Amount(
        'actions',
        'The last one is closest to the thumb, so put the most used one there',
        3,
        min: 1,
        max: 5,
      ),
      Flag(
        'danger',
        'On an LAction: whether it deletes something',
        start: true,
      ),
      Note('LAction.onPressed', 'Called after the sheet has closed.'),
    ],
    cases: const [
      Case('One item', 'Opens from More on a detail screen.'),
      Case('Everything', 'Five things to do.', {'actions': 5}),
      Case('Only one', 'Better as a button on the screen.', {'actions': 1}),
    ],
    show: (context, v) => LButton.quiet(
      label: 'More',
      icon: LIcons.more,
      onPressed: () => showLActions(
        context,
        title: v.text('title'),
        actions: [
          for (final (i, (label, icon, _, _))
              in _actions.take(v.number('actions')).indexed)
            LAction(
              label: label,
              icon: icon,
              danger: i == 0 && v.on('danger'),
              onPressed: () => v.called('onPressed() of $label'),
            ),
        ],
      ),
    ),
    code: (v) => call('showLActions', [
      'context',
      arg('title', quote(v.text('title'))),
      'actions: ${items([
        for (final (i, (label, _, icon, press)) in _actions.take(v.number('actions')).indexed) call('LAction', ["label: '$label'", 'icon: LIcons.$icon', if (i == 0 && v.on('danger')) 'danger: true', 'onPressed: $press']),
      ])}',
    ]),
  ),
]);

(Widget, String) _iconOf(Values v) => switch (v.text('constructor')) {
  '.danger' => (LIcons.trash, 'trash'),
  '.active' => (LIcons.undo, 'undo'),
  _ => v.on('progress') ? (LIcons.upload, 'upload') : (LIcons.send, 'send'),
};

/// A button with three seconds of pretend work.
class _LiveButton extends StatefulWidget {
  const _LiveButton(this.values);

  final Values values;

  @override
  State<_LiveButton> createState() => _LiveButtonState();
}

class _LiveButtonState extends State<_LiveButton> {
  final ValueNotifier<double> _progress = ValueNotifier(0);
  Timer? _timer;

  Future<void> _work() {
    widget.values.called('onPressed()');
    final done = Completer<void>();
    _progress.value = 0;
    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      _progress.value = (timer.tick / 30).clamp(0, 1);
      if (timer.tick < 30) return;
      timer.cancel();
      done.complete();
    });
    return done.future;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.values;
    final make = switch (v.text('constructor')) {
      '.quiet' => LButton.quiet,
      '.danger' => LButton.danger,
      '.active' => LButton.active,
      _ => LButton.new,
    };
    final button = make(
      label: v.text('label'),
      icon: v.on('icon') ? _iconOf(v).$1 : null,
      busyLabel: v.maybe('busyLabel'),
      doneLabel: v.maybe('doneLabel'),
      progress: v.on('progress') ? _progress : null,
      expand: v.on('expand'),
      onPressed: switch (v.text('onPressed')) {
        'future' => _work,
        _ => v.callback('onPressed'),
      },
    );
    if (v.text('constructor') != '.active') return button;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Luwes.of(context).colors.ink,
        borderRadius: Luwes.cornersOf(context),
      ),
      child: Padding(padding: const EdgeInsets.all(LSpace.s4), child: button),
    );
  }
}
