import 'package:flutter/widgets.dart';
import 'package:luwes/luwes.dart';

import 'part.dart';

final sheetParts = PartGroup('Sheets', [
  Part(
    name: 'showLSheet',
    about: 'Opens something small over the current screen.',
    options: const [
      Words('title', 'What the sheet is about', 'Show'),
      Words('closeLabel', 'The close button. "Close" if you leave it out'),
      Flag('primary', 'Builds a main action beside the close button'),
      Note('builder', 'Builds the content.'),
    ],
    cases: const [
      Case('Filter', 'Works at once, so closing is enough.'),
      Case('With an action', 'Nothing happens until it is pressed.', {
        'title': 'Remind the client',
        'closeLabel': 'Not now',
        'primary': true,
      }),
    ],
    show: (context, v) => LButton.quiet(
      label: 'Open the sheet',
      onPressed: () {
        showLSheet<String>(
          context,
          title: v.text('title'),
          closeLabel: v.maybe('closeLabel'),
          primary: v.on('primary')
              ? (context) => LButton(
                  label: 'Send',
                  onPressed: () => Navigator.of(context).pop('sent'),
                )
              : null,
          builder: (context) => const _Filters(),
        ).then((answer) {
          v.tell('Closed with ${answer == null ? 'null' : quote(answer)}');
        });
      },
    ),
    code: (v) => call('showLSheet<void>', [
      'context',
      arg('title', quote(v.text('title'))),
      arg('closeLabel', v.quoted('closeLabel')),
      if (v.on('primary'))
        'primary: (context) => ${call('LButton', ["label: 'Send'", 'onPressed: send'])}',
      'builder: (context) => ${call('LGroup', ['children: rows'])}',
    ]),
  ),
  Part(
    name: 'showLConfirm',
    about: 'Asks first, only for what cannot be taken back.',
    options: const [
      Words('title', 'The question', r'Pay $4,250 to Jasmine Clinic?'),
      Words(
        'consequence',
        'What happens and cannot be undone',
        'The money leaves your account at once.',
      ),
      Words('confirmLabel', 'Says what it does, not "Yes"', r'Pay $4,250'),
      Words('cancelLabel', 'The safe answer. "Cancel" if you leave it out'),
      Flag('danger', 'Whether something is lost'),
      Amount('wait', 'Seconds until it can be confirmed', 1, max: 5),
    ],
    cases: const [
      Case('Payment', 'The safe answer is closest to the thumb.'),
      Case('Delete for good', 'Red, because something is lost.', {
        'title': 'Delete your account?',
        'consequence': 'All invoices are deleted. Nobody can bring them back.',
        'confirmLabel': 'Delete account',
        'cancelLabel': 'Keep it',
        'danger': true,
      }),
      Case('Longer pause', 'When reading matters more than speed.', {
        'wait': 4,
      }),
    ],
    show: (context, v) => LButton.quiet(
      label: 'Ask',
      onPressed: () {
        showLConfirm(
          context,
          title: v.text('title'),
          consequence: v.text('consequence'),
          confirmLabel: v.text('confirmLabel'),
          cancelLabel: v.maybe('cancelLabel'),
          danger: v.on('danger'),
          wait: Duration(seconds: v.number('wait')),
        ).then((sure) => v.tell('Completed with $sure'));
      },
    ),
    code: (v) =>
        'final sure = await ${call('showLConfirm', ['context', arg('title', quote(v.text('title'))), arg('consequence', quote(v.text('consequence'))), arg('confirmLabel', quote(v.text('confirmLabel'))), arg('cancelLabel', v.quoted('cancelLabel')), if (v.on('danger')) 'danger: true', if (v.number('wait') != 1) 'wait: const Duration(seconds: ${v.number('wait')})'])};',
    why:
        'In security questions on computers, holding people back for a moment '
        'made a good decision two to three times more likely. '
        'Bravo-Lillo et al., 2013.',
  ),
]);

class _Filters extends StatefulWidget {
  const _Filters();

  @override
  State<_Filters> createState() => _FiltersState();
}

class _FiltersState extends State<_Filters> {
  bool _paid = true;
  bool _drafts = false;

  @override
  Widget build(BuildContext context) => LGroup(
    children: [
      LSwitch(
        label: 'Paid invoices',
        value: _paid,
        onChanged: (on) => setState(() => _paid = on),
      ),
      LSwitch(
        label: 'Drafts',
        value: _drafts,
        onChanged: (on) => setState(() => _drafts = on),
      ),
    ],
  );
}
