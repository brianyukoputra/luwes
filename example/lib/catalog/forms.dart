import 'package:flutter/widgets.dart';
import 'package:luwes/luwes.dart';

import 'part.dart';

const _enabled = Flag(
  'onChanged',
  'Called with the new value. Null disables it',
  start: true,
);

const _options = [
  ('email', 'Email', 'Right after you send it'),
  ('letter', 'Letter', 'Arrives in two to three days'),
  ('phone', 'Phone call', 'We call during office hours'),
  ('none', 'Nothing', 'You tell the client yourself'),
];

final formParts = PartGroup('Forms', [
  Part(
    name: 'LForm',
    about: 'Sends fields together and moves to the first one that is wrong.',
    options: const [
      Amount('fields', 'How many fields the builder makes', 1, min: 1, max: 2),
      Note(
        'onSubmit',
        'Called when every field is right. An LButton shows the progress of '
            'the future it returns.',
      ),
      Note('builder', 'Builds the fields and gives you submit.'),
    ],
    cases: const [
      Case('One field', 'Press Save while it is empty.'),
      Case('Two fields', 'Focus goes to the first wrong one.', {'fields': 2}),
    ],
    idle: (_) => 'onSubmit waits until every field is right.',
    show: (context, v) => LForm(
      onSubmit: () {
        v.called('onSubmit()');
        return Future<void>.delayed(const Duration(seconds: 2));
      },
      builder: (context, submit) => Column(
        spacing: LSpace.s4,
        children: [
          LField(label: 'Client name', validate: _filled),
          if (v.number('fields') > 1)
            LField(
              label: 'Phone number',
              hint: 'At least 10 digits',
              keyboardType: TextInputType.phone,
              validate: _tenDigits,
            ),
          LButton(
            label: 'Save client',
            busyLabel: 'Saving',
            doneLabel: 'Saved',
            expand: true,
            onPressed: submit,
          ),
        ],
      ),
    ),
    code: (v) => call('LForm', [
      'onSubmit: () => api.save(client)',
      'builder: (context, submit) => ${call('Column', [
        'children: ${items([
          call('LField', ["label: 'Client name'", 'validate: filled']),
          if (v.number('fields') > 1) call('LField', ["label: 'Phone number'", "hint: 'At least 10 digits'", 'validate: tenDigits']),
          call('LButton', ["label: 'Save client'", 'onPressed: submit']),
        ])}',
      ])}',
    ]),
    why:
        'Messages that appear while people fill in gave the worst results in '
        'two studies. Bargas-Avila et al., 2007.',
  ),
  Part(
    name: 'LField',
    about: 'A text field that is quiet at first and helps when it is wrong.',
    options: const [
      Words('label', 'Names what goes in the field', 'Client name'),
      Words('hint', 'The expected format, shown before people type'),
      Words('before', 'A fixed text at the start'),
      Words('after', 'A fixed text at the end'),
      Pick('keyboardType', 'Which keyboard appears', [
        'text',
        'number',
        'phone',
        'emailAddress',
      ]),
      Pick('validateOn', 'When it first says that something is wrong', [
        'submit',
        'blur',
      ]),
      Amount('lines', 'Above 1 it grows with the text', 1, min: 1, max: 4),
      Flag('validate', 'Returns what is wrong, or null'),
      Flag('secret', 'Hides the text, with a button to show it'),
      Flag('readOnly', 'Can be read and copied, not changed'),
      Flag('enabled', 'Off turns it gray', start: true),
      Note('controller', 'Holds the text. It makes its own without one.'),
      Note('initialValue', 'The text it starts with.'),
      Note('onChanged, onSubmitted, onSaved', 'Called with the text.'),
      Note('textInputAction', 'The action key of the keyboard.'),
      Note('textCapitalization', 'What the keyboard writes in capitals.'),
      Note('autofillHints', 'What the system may fill in.'),
      Note('inputFormatters', 'Changes text as it is typed.'),
      Note('focusNode, autofocus', 'Controls keyboard focus.'),
    ],
    cases: const [
      Case('Name', 'Only a label.'),
      Case(
        'With a rule',
        'Type a few digits and leave the field. The message follows until it '
            'is right.',
        {
          'label': 'Phone number',
          'hint': 'At least 10 digits',
          'keyboardType': 'phone',
          'validateOn': 'blur',
          'validate': true,
        },
      ),
      Case('Money', 'The sign is not part of the text.', {
        'label': 'Amount',
        'before': r'$',
        'keyboardType': 'number',
      }),
      Case('With a unit', 'So that nobody types it.', {
        'label': 'Weight',
        'after': 'kg',
        'keyboardType': 'number',
      }),
      Case('Password', 'People can check what they typed.', {
        'label': 'Password',
        'hint': 'At least 12 characters',
        'secret': true,
      }),
      Case('Long text', 'Starts with three lines.', {
        'label': 'Note',
        'hint': 'Only you can see this',
        'lines': 3,
      }),
    ],
    idle: (v) => !v.on('enabled')
        ? 'Disabled, because enabled is false.'
        : v.on('readOnly')
        ? 'Only to read and copy.'
        : 'Type in it to see what it calls.',
    show: (context, v) => LField(
      // Some options only count when the field is made.
      key: ValueKey('${v.on('secret')} ${v.on('validate')}'),
      label: v.text('label'),
      hint: v.maybe('hint'),
      before: v.maybe('before'),
      after: v.maybe('after'),
      keyboardType: switch (v.text('keyboardType')) {
        'number' => TextInputType.number,
        'phone' => TextInputType.phone,
        'emailAddress' => TextInputType.emailAddress,
        _ => TextInputType.text,
      },
      validateOn: LValidate.values.byName(v.text('validateOn')),
      validate: v.on('validate') ? _tenDigits : null,
      lines: v.on('secret') ? 1 : v.number('lines'),
      secret: v.on('secret'),
      readOnly: v.on('readOnly'),
      enabled: v.on('enabled'),
      onChanged: (text) =>
          v.called('onChanged(${v.on('secret') ? '…' : quote(text)})'),
    ),
    code: (v) => call('LField', [
      arg('label', quote(v.text('label'))),
      arg('hint', v.quoted('hint')),
      arg('before', v.quoted('before')),
      arg('after', v.quoted('after')),
      if (v.text('keyboardType') != 'text')
        'keyboardType: TextInputType.${v.text('keyboardType')}',
      if (v.on('validate')) 'validate: tenDigits',
      if (v.text('validateOn') != 'submit')
        'validateOn: LValidate.${v.text('validateOn')}',
      if (v.on('secret')) 'secret: true',
      if (v.number('lines') > 1 && !v.on('secret'))
        'lines: ${v.number('lines')}',
      if (v.on('readOnly')) 'readOnly: true',
      if (!v.on('enabled')) 'enabled: false',
      'controller: controller',
    ]),
    why:
        'A label above the field is read together with it, in one look. '
        'Penzo, 2006.',
  ),
  Part(
    name: 'LSwitch',
    about: 'Turns one thing on or off, at once.',
    options: const [
      Words('label', 'What is on or off', 'Reminders'),
      Words('hint', 'What it does'),
      Flag('value', 'Whether it is on', start: true),
      _enabled,
    ],
    cases: const [
      Case('Setting', 'It works at once, without a save button.'),
      Case('With a hint', 'When the label is not enough.', {
        'hint': 'Three days before the due date',
      }),
      Case('Not now', 'Visible, but something else must be on first.', {
        'value': false,
        'onChanged': false,
      }),
    ],
    show: (context, v) => LGroup(
      children: [
        LSwitch(
          label: v.text('label'),
          hint: v.maybe('hint'),
          value: v.on('value'),
          onChanged: v.on('onChanged') ? (on) => v.change('value', on) : null,
        ),
      ],
    ),
    code: (v) => _onOff('LSwitch', v),
  ),
  Part(
    name: 'LCheck',
    about: 'Agrees to something, or picks any number from a list.',
    options: const [
      Words('label', 'What is agreed to or picked', 'Send me a copy'),
      Words('hint', 'More about it'),
      Flag('value', 'Whether it is ticked'),
      _enabled,
    ],
    cases: const [
      Case('In a form', 'It counts once the form is sent.'),
      Case('With a hint', 'When the label is not enough.', {
        'label': 'I have read the terms',
        'hint': 'Two pages, last changed in March',
      }),
      Case('Not now', 'Visible, but it cannot be changed.', {
        'value': true,
        'onChanged': false,
      }),
    ],
    show: (context, v) => LGroup(
      children: [
        LCheck(
          label: v.text('label'),
          hint: v.maybe('hint'),
          value: v.on('value'),
          onChanged: v.on('onChanged') ? (on) => v.change('value', on) : null,
        ),
      ],
    ),
    code: (v) => _onOff('LCheck', v),
  ),
  Part(
    name: 'LChoice',
    about: 'Picks one from a list where every option has its own line.',
    options: const [
      Words('title', 'The question, above the options', 'Remind the client by'),
      Pick('value', 'The current choice, or null while there is none', [
        'email',
        'letter',
        'phone',
        'none',
        'null',
      ]),
      Amount('options', 'LOptions with a value and a label', 3, min: 2, max: 4),
      Flag('hint', 'On an LOption: more about it'),
      _enabled,
    ],
    cases: const [
      Case('Pick one', 'All options are in sight.'),
      Case('With hints', 'When the difference needs explaining.', {
        'hint': true,
      }),
      Case('Nothing chosen', 'When there is no sensible default.', {
        'value': 'null',
      }),
      Case('Not now', 'Visible, but it cannot be changed.', {
        'onChanged': false,
      }),
    ],
    show: (context, v) => LChoice<String>(
      title: v.maybe('title'),
      options: [
        for (final (value, label, hint) in _options.take(v.number('options')))
          LOption(value, label, hint: v.on('hint') ? hint : null),
      ],
      value: v.text('value') == 'null' ? null : v.text('value'),
      onChanged: v.on('onChanged') ? (value) => v.change('value', value) : null,
    ),
    code: (v) => call('LChoice<String>', [
      arg('title', v.quoted('title')),
      'options: ${items([
        for (final (value, label, hint) in _options.take(v.number('options'))) call('LOption', ["'$value'", "'$label'", if (v.on('hint')) "hint: '$hint'"]),
      ], constant: true)}',
      'value: ${v.text('value') == 'null' ? 'null' : "'${v.text('value')}'"}',
      'onChanged: ${v.on('onChanged') ? 'choose' : 'null'}',
    ]),
  ),
  Part(
    name: 'LSegments',
    about: 'Picks one of two to four short options that sit side by side.',
    options: const [
      Words('label', 'Names the choice, above it', 'Show'),
      Amount('options', 'LOptions with a value and a label', 3, min: 2, max: 4),
      Amount('value', 'The current choice', 0, max: 3),
      _enabled,
    ],
    cases: const [
      Case('Three', 'Short words of about the same length.'),
      Case('Two', 'Either this or that.', {
        'label': 'Holding hand',
        'options': 2,
      }),
      Case('Four', 'The most that fits. Use LChoice for more.', {'options': 4}),
      Case('Not now', 'Visible, but it cannot be changed.', {
        'onChanged': false,
      }),
    ],
    show: (context, v) => LSegments<int>(
      label: v.maybe('label'),
      options: [
        for (final (i, label) in _segments(v).indexed) LOption(i, label),
      ],
      value: v.number('value').clamp(0, v.number('options') - 1),
      onChanged: v.on('onChanged') ? (value) => v.change('value', value) : null,
    ),
    code: (v) => call('LSegments<int>', [
      arg('label', v.quoted('label')),
      'options: ${items([for (final (i, label) in _segments(v).indexed) "LOption($i, '$label')"], constant: true)}',
      'value: ${v.number('value').clamp(0, v.number('options') - 1)}',
      'onChanged: ${v.on('onChanged') ? 'choose' : 'null'}',
    ]),
  ),
  Part(
    name: 'LChip',
    about: 'Narrows a list, on or off, in a row with others.',
    options: const [
      Words('label', 'One or two words', 'Unpaid'),
      Flag('selected', 'Whether it is on', start: true),
      _enabled,
    ],
    cases: const [
      Case('On', 'A tick shows it too, not only the color.'),
      Case('Off', 'The list is not narrowed by it.', {'selected': false}),
      Case('Not now', 'Visible, but it cannot be changed.', {
        'selected': false,
        'onChanged': false,
      }),
    ],
    show: (context, v) => LChip(
      label: v.text('label'),
      selected: v.on('selected'),
      onChanged: v.on('onChanged') ? (on) => v.change('selected', on) : null,
    ),
    code: (v) => call('LChip', [
      arg('label', quote(v.text('label'))),
      'selected: ${v.on('selected')}',
      'onChanged: ${v.on('onChanged') ? 'choose' : 'null'}',
    ]),
    why:
        'It looks 44 tall but can be pressed over 58, which is 9.2 mm: enough '
        'for single taps with a thumb. Parhi, Karlson & Bederson, 2006.',
  ),
  Part(
    name: 'LStepper',
    about: 'Raises or lowers a small number. Hold a button to go faster.',
    options: const [
      Words('label', 'What is counted', 'Guests'),
      Words('hint', 'More about it'),
      Amount('value', 'The current number', 2, max: 99),
      Amount('min', 'The lowest number', 0, max: 10),
      Amount('max', 'The highest number', 99, min: 11, max: 99),
      Amount('step', 'How much one press changes', 1, min: 1, max: 10),
      Flag('format', 'Writes the number, such as "14 days"'),
      _enabled,
    ],
    cases: const [
      Case('Count', 'A few of something.'),
      Case('In steps', 'One press is a week.', {
        'label': 'Time to pay',
        'value': 14,
        'min': 7,
        'max': 90,
        'step': 7,
        'format': true,
      }),
      Case('At the limit', 'The button that cannot go on is disabled.', {
        'value': 0,
        'hint': 'Leave it at 0 when you come alone',
      }),
      Case('Not now', 'Visible, but it cannot be changed.', {
        'onChanged': false,
      }),
    ],
    show: (context, v) => LGroup(
      children: [
        LStepper(
          label: v.text('label'),
          hint: v.maybe('hint'),
          value: _between(v),
          min: v.number('min'),
          max: v.number('max'),
          step: v.number('step'),
          format: v.on('format') ? (value) => '$value days' : null,
          onChanged: v.on('onChanged')
              ? (value) => v.change('value', value)
              : null,
        ),
      ],
    ),
    code: (v) => call('LStepper', [
      arg('label', quote(v.text('label'))),
      arg('hint', v.quoted('hint')),
      'value: ${_between(v)}',
      if (v.number('min') != 0) 'min: ${v.number('min')}',
      if (v.number('max') != 99) 'max: ${v.number('max')}',
      if (v.number('step') != 1) 'step: ${v.number('step')}',
      if (v.on('format')) r"format: (value) => '$value days'",
      'onChanged: ${v.on('onChanged') ? 'choose' : 'null'}',
    ]),
  ),
  Part(
    name: 'LSlider',
    about: 'Picks a rough value from a range by sliding.',
    options: const [
      Words('label', 'What is set', 'Deposit'),
      Amount('value', 'The current value', 40, max: 100, step: 5),
      Amount('min', 'The value at the start', 0, max: 50, step: 10),
      Amount('max', 'The value at the end', 100, min: 60, max: 100, step: 10),
      Amount(
        'steps',
        'How many equal steps. 0 is null: it slides freely',
        20,
        max: 20,
      ),
      Flag('format', 'Writes the value, such as "40%"', start: true),
      _enabled,
    ],
    cases: const [
      Case('Percent', 'Jumps by 5.'),
      Case('Free', 'For a value that does not need to be exact.', {
        'label': 'Volume',
        'steps': 0,
        'format': false,
      }),
      Case('Few steps', 'Each step can be felt.', {
        'label': 'Quality',
        'value': 50,
        'steps': 4,
      }),
      Case('Not now', 'Visible, but it cannot be changed.', {
        'onChanged': false,
      }),
    ],
    show: (context, v) => LSlider(
      label: v.text('label'),
      value: _between(v).toDouble(),
      min: v.number('min').toDouble(),
      max: v.number('max').toDouble(),
      steps: v.number('steps') == 0 ? null : v.number('steps'),
      format: v.on('format') ? (value) => '${value.round()}%' : null,
      onChanged: v.on('onChanged')
          ? (value) => v.change('value', value.round())
          : null,
    ),
    code: (v) => call('LSlider', [
      arg('label', quote(v.text('label'))),
      'value: ${_between(v)}',
      if (v.number('min') != 0) 'min: ${v.number('min')}',
      'max: ${v.number('max')}',
      if (v.number('steps') != 0) 'steps: ${v.number('steps')}',
      if (v.on('format')) r"format: (value) => '${value.round()}%'",
      'onChanged: ${v.on('onChanged') ? 'choose' : 'null'}',
    ]),
  ),
]);

int _between(Values v) =>
    v.number('value').clamp(v.number('min'), v.number('max'));

List<String> _segments(Values v) => switch (v.number('options')) {
  2 => ['Left', 'Right'],
  3 => ['All', 'Unpaid', 'Paid'],
  _ => ['Day', 'Week', 'Month', 'Year'],
};

String _onOff(String name, Values v) => call(name, [
  arg('label', quote(v.text('label'))),
  arg('hint', v.quoted('hint')),
  'value: ${v.on('value')}',
  'onChanged: ${v.on('onChanged') ? 'choose' : 'null'}',
]);

String? _filled(String value) =>
    value.trim().isEmpty ? 'Enter the client name' : null;

String? _tenDigits(String value) {
  final left = 10 - value.replaceAll(RegExp(r'\D'), '').length;
  if (left <= 0) return null;
  return '$left more digit${left == 1 ? '' : 's'} needed';
}
