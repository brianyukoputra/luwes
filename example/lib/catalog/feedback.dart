import 'package:flutter/widgets.dart';
import 'package:luwes/luwes.dart';

import 'part.dart';

final feedbackParts = PartGroup('Feedback', [
  Part(
    name: 'LUndo',
    about: 'Offers to take back what was just done, in place of asking first.',
    options: const [
      Words('message', 'What was done', 'Jasmine Clinic invoice deleted'),
      Flag('onExpired', 'Runs when the offer ends without being used'),
      Note('onUndo', 'Takes it back.'),
      Note('LUndo.close', 'Ends the offer now.'),
    ],
    cases: const [
      Case('Deleted', 'Press the button. The offer stays for 8 seconds.'),
      Case('Archived', 'The same for anything that can be taken back.', {
        'message': 'Moved to the archive',
      }),
      Case('Delete for good', 'Only once nobody can take it back.', {
        'onExpired': true,
      }),
    ],
    show: (context, v) => LButton.danger(
      label: 'Delete invoice',
      icon: LIcons.trash,
      onPressed: () => LUndo.show(
        context,
        message: v.text('message'),
        onUndo: () => v.called('onUndo()'),
        onExpired: v.callback('onExpired'),
      ),
    ),
    code: (v) => call('LUndo.show', [
      'context',
      arg('message', quote(v.text('message'))),
      'onUndo: restore',
      if (v.on('onExpired')) 'onExpired: deleteForGood',
    ]),
    why:
        'People get used to accepting questions without reading them, a study '
        'with 80,000 of them found. It did not test undo itself. '
        'Böhme & Köpsell, 2010.',
  ),
  Part(
    name: 'LProgress',
    about: 'Shows work in a way that fits how long it has taken.',
    options: const [
      Words('label', 'What is going on', 'Uploading 12 photos'),
      Flag('value', 'From 0 to 1. Leave it out when unknown', start: true),
      Flag('onCancel', 'Stops the work. Offered after 10 seconds', start: true),
    ],
    cases: const [
      Case(
        'Upload',
        'Watch it: nothing for a second, then a bar, and after '
            '10 seconds a percentage and Cancel.',
      ),
      Case('Unknown length', 'When nobody knows how long it takes.', {
        'label': 'Looking for clients',
        'value': false,
        'onCancel': false,
      }),
      Case('Cannot stop', 'Without a way to cancel.', {
        'label': 'Installing the update',
        'onCancel': false,
      }),
    ],
    idle: (v) =>
        v.on('onCancel') ? 'Cancel appears after 10 seconds.' : onlyToRead(v),
    show: (context, v) => _LiveProgress(v),
    code: (v) => call('LProgress', [
      arg('label', quote(v.text('label'))),
      if (v.on('value')) 'value: sent / total',
      if (v.on('onCancel')) 'onCancel: stop',
    ]),
    why:
        'Stripes that move back and slow down make the same wait feel 11% '
        'shorter. Harrison, Yeo & Hudson, 2010.',
  ),
  Part(
    name: 'LNotice',
    about: 'A message that stays on the screen, with a way to act on it.',
    options: const [
      Words('title', 'The point in a few words', 'New prices from March'),
      Words(
        'message',
        'What happened and what to do about it',
        'Invoices you already sent do not change.',
      ),
      Pick('tone', 'What it means', [
        'neutral',
        'success',
        'warning',
        'danger',
      ]),
      Flag('action', 'Often an LButton.quiet'),
    ],
    cases: const [
      Case('Information', 'Neither good nor bad.'),
      Case('It worked', 'When people would wonder otherwise.', {
        'title': 'Backup done',
        'message': 'Everything is safe on this phone.',
        'tone': 'success',
      }),
      Case('Take care', 'Work goes on, with a limit.', {
        'title': 'No connection',
        'message': 'Changes are saved on this phone first.',
        'tone': 'warning',
      }),
      Case('It failed', 'Says what to do next.', {
        'title': 'Not sent',
        'message': 'Check the phone number, then try again.',
        'tone': 'danger',
        'action': true,
      }),
    ],
    idle: ifAction,
    show: (context, v) => LNotice(
      title: v.maybe('title'),
      message: v.text('message'),
      tone: LTone.values.byName(v.text('tone')),
      action: v.on('action')
          ? LButton.quiet(
              label: 'Try again',
              onPressed: () => v.called('onPressed()'),
            )
          : null,
    ),
    code: (v) => call('LNotice', [
      arg('title', v.quoted('title')),
      arg('message', quote(v.text('message'))),
      if (v.text('tone') != 'neutral') 'tone: LTone.${v.text('tone')}',
      if (v.on('action'))
        'action: ${call('LButton.quiet', ["label: 'Try again'", 'onPressed: open'])}',
    ]),
  ),
  Part(
    name: 'LSkeleton',
    about: 'Gray rows in the shape of a list that is loading.',
    options: const [
      Words('label', 'Read by screen readers', 'Loading invoices'),
      Amount('rows', 'How many rows there are', 3, min: 1, max: 6),
    ],
    cases: const [
      Case('A short list', 'When the shape is known.'),
      Case('One row', 'More at the end of a list.', {'rows': 1}),
      Case('A long list', 'Fills the screen.', {'rows': 6}),
    ],
    idle: onlyToRead,
    show: (context, v) =>
        LSkeleton(label: v.text('label'), rows: v.number('rows')),
    code: (v) => call('LSkeleton', [
      arg('label', quote(v.text('label'))),
      if (v.number('rows') != 4) 'rows: ${v.number('rows')}',
    ]),
    why:
        'Use it when it fits, not by default: a study found no significant '
        'difference with a spinner. Mejtoft, Långström & Söderström, 2018.',
  ),
]);

/// Eighteen seconds of pretend work, again and again.
class _LiveProgress extends StatefulWidget {
  const _LiveProgress(this.values);

  final Values values;

  @override
  State<_LiveProgress> createState() => _LiveProgressState();
}

class _LiveProgressState extends State<_LiveProgress>
    with SingleTickerProviderStateMixin {
  late final AnimationController _work = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  );
  int _round = 0;

  @override
  void initState() {
    super.initState();
    _work
      ..addStatusListener((status) {
        if (status.isCompleted) _restart();
      })
      ..forward();
  }

  void _restart() {
    setState(() => _round++);
    _work.forward(from: 0);
  }

  void _cancel() {
    widget.values.called('onCancel()');
    _restart();
  }

  @override
  void dispose() {
    _work.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.values;
    // Tall enough for its last stage, so that the page does not jump.
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 136),
      child: AnimatedBuilder(
        animation: _work,
        builder: (context, _) => LProgress(
          key: ValueKey(_round),
          label: v.text('label'),
          value: v.on('value') ? _work.value : null,
          onCancel: v.on('onCancel') ? _cancel : null,
        ),
      ),
    );
  }
}
