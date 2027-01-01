import 'package:luwes/luwes.dart';

import 'part.dart';

const _rows = [
  ('Lantern Studio', 'Due tomorrow', r'$6,500'),
  ('Jasmine Clinic', 'Due January 12', r'$4,250'),
  ('Daylight Store', 'Seen 2 days ago', r'$3,900'),
  ('Harbor Library', 'Sent yesterday', r'$2,300'),
];

final listParts = PartGroup('Lists', [
  Part(
    name: 'LGroup',
    about: 'Puts rows that belong together on one card.',
    options: const [
      Words('title', 'Names the group, above the card', 'Unpaid'),
      Words('note', 'Explains the group, below the card'),
      Amount(
        'children',
        'Usually LRows, with a line between',
        3,
        min: 1,
        max: 4,
      ),
    ],
    cases: const [
      Case('With a title', 'One of several groups on a screen.'),
      Case('With a note', 'When the group needs a few more words.', {
        'title': 'Reminders',
        'note': 'Clients get an email three days before the due date.',
        'children': 1,
      }),
      Case('Only rows', 'When the screen title says enough.', {'title': ''}),
    ],
    show: (context, v) => LGroup(
      title: v.maybe('title'),
      note: v.maybe('note'),
      children: [
        for (final (title, _, value) in _rows.take(v.number('children')))
          LRow(
            title: title,
            value: value,
            onPressed: () => v.called('onPressed() of $title'),
          ),
      ],
    ),
    code: (v) => call('LGroup', [
      arg('title', v.quoted('title')),
      arg('note', v.quoted('note')),
      'children: ${items([
        for (final (title, _, value) in _rows.take(v.number('children'))) call('LRow', ["title: '$title'", 'value: ${quote(value)}', 'onPressed: open']),
      ])}',
    ]),
  ),
  Part(
    name: 'LRow',
    about: 'One line of a list, at least 64 high so that it is easy to hit.',
    options: const [
      Words('title', 'What the row is about', 'Jasmine Clinic'),
      Words('subtitle', 'More about it, on a second line', 'Due January 12'),
      Words('value', 'At the end of the row', r'$4,250'),
      Pick('leading', 'Before the title', ['none', 'icon', 'avatar']),
      Flag('trailing', 'After the row, with its own touch target'),
      Flag('chevron', 'Shows that it opens another screen'),
      Flag('onPressed', 'Without it the row is only for reading', start: true),
    ],
    cases: const [
      Case('Amount', 'An invoice, a price or a total.'),
      Case('Person', 'Opens the person.', {
        'subtitle': 'jasmine@example.com',
        'value': '',
        'leading': 'avatar',
        'chevron': true,
      }),
      Case('Setting', 'Shows what is chosen now.', {
        'title': 'Language',
        'subtitle': '',
        'value': 'English',
        'leading': 'icon',
        'chevron': true,
      }),
      Case('With an action', 'The button is never pressed by the row.', {
        'subtitle': '',
        'value': '',
        'leading': 'avatar',
        'trailing': true,
      }),
      Case('Only to read', 'It does nothing when pressed.', {
        'title': 'Design',
        'subtitle': '32 hours',
        'value': r'$2,550',
        'onPressed': false,
      }),
    ],
    show: (context, v) => LGroup(
      children: [
        LRow(
          title: v.text('title'),
          subtitle: v.maybe('subtitle'),
          value: v.maybe('value'),
          leading: switch (v.text('leading')) {
            'icon' => LIcons.settings,
            'avatar' => LAvatar(v.text('title')),
            _ => null,
          },
          trailing: v.on('trailing')
              ? LIconButton(
                  icon: LIcons.trash,
                  label: 'Delete ${v.text('title')}',
                  danger: true,
                  onPressed: () => v.called('onPressed() of the button'),
                )
              : null,
          chevron: v.on('chevron'),
          onPressed: v.callback('onPressed'),
        ),
      ],
    ),
    code: (v) => call('LRow', [
      arg('title', quote(v.text('title'))),
      arg('subtitle', v.quoted('subtitle')),
      switch (v.text('leading')) {
        'icon' => 'leading: LIcons.settings',
        'avatar' => 'leading: LAvatar(${quote(v.text('title'))})',
        _ => null,
      },
      arg('value', v.quoted('value')),
      if (v.on('trailing'))
        'trailing: ${call('LIconButton', ['icon: LIcons.trash', "label: 'Delete client'", 'danger: true', 'onPressed: remove'])}',
      if (v.on('chevron')) 'chevron: true',
      if (v.on('onPressed')) 'onPressed: open',
    ]),
    why:
        'Touch is accurate to 7 mm in the middle of the screen but only to '
        '12 mm in the corners. Hoober, 2017.',
  ),
  Part(
    name: 'LAvatar',
    about: 'A person or company as a picture, or as initials until then.',
    options: const [
      Words(
        'name',
        'The first argument: whose picture it is',
        'Jasmine Clinic',
      ),
      Amount('size', 'Width and height', 44, min: 28, max: 92, step: 8),
      Note('image', 'The picture. Initials show while there is none.'),
    ],
    cases: const [
      Case('In a list', 'At the start of a row.'),
      Case('One word', 'One name gives one letter.', {'name': 'Ayu'}),
      Case('Three words', 'It takes the first and the last.', {
        'name': 'Harbor City Library',
      }),
      Case('Large', 'At the top of a profile.', {'size': 84}),
    ],
    idle: onlyToRead,
    show: (context, v) =>
        LAvatar(v.text('name'), size: v.number('size').toDouble()),
    code: (v) => call('LAvatar', [
      quote(v.text('name')),
      if (v.number('size') != 44) 'size: ${v.number('size')}',
    ]),
  ),
  Part(
    name: 'LBadge',
    about: 'A short state, in one or two words.',
    options: const [
      Words('label', 'The first argument: one or two words', 'Draft'),
      Pick('tone', 'What it means', [
        'neutral',
        'success',
        'warning',
        'danger',
      ]),
    ],
    cases: const [
      Case('Draft', 'Neither good nor bad.'),
      Case('Paid', 'It worked.', {'label': 'Paid', 'tone': 'success'}),
      Case('Due tomorrow', 'It needs care.', {
        'label': 'Due tomorrow',
        'tone': 'warning',
      }),
      Case('Overdue', 'Something went wrong.', {
        'label': 'Overdue',
        'tone': 'danger',
      }),
    ],
    idle: onlyToRead,
    show: (context, v) =>
        LBadge(v.text('label'), tone: LTone.values.byName(v.text('tone'))),
    code: (v) => call('LBadge', [
      quote(v.text('label')),
      if (v.text('tone') != 'neutral') 'tone: LTone.${v.text('tone')}',
    ]),
    why:
        'Every tone has its own icon, so that color never explains anything '
        'alone.',
  ),
  Part(
    name: 'LEmpty',
    about: 'What a screen shows when there is nothing to list.',
    options: const [
      Pick('icon', 'Often one of LIcons', [
        'receipt',
        'search',
        'check',
        'bell',
      ]),
      Words('title', 'What is missing', 'No invoices yet'),
      Words(
        'message',
        'What will appear here and how to begin',
        'Invoices you send will be listed here.',
      ),
      Flag('action', 'The way to begin, if it is not in the dock already'),
    ],
    cases: const [
      Case('First time', 'Says what will appear here.'),
      Case('Nothing found', 'Offers a way out.', {
        'icon': 'search',
        'title': 'Nothing found',
        'message': 'No client is called that.',
        'action': true,
      }),
      Case('All done', 'Being empty is good news.', {
        'icon': 'check',
        'title': 'Everything is paid',
        'message': 'New invoices will be listed here.',
      }),
    ],
    idle: ifAction,
    show: (context, v) => LEmpty(
      icon: LIcons.all[v.text('icon')]!,
      title: v.text('title'),
      message: v.text('message'),
      action: v.on('action')
          ? LButton.quiet(
              label: 'Show all',
              onPressed: () => v.called('onPressed()'),
            )
          : null,
    ),
    code: (v) => call('LEmpty', [
      'icon: LIcons.${v.text('icon')}',
      arg('title', quote(v.text('title'))),
      arg('message', quote(v.text('message'))),
      if (v.on('action'))
        'action: ${call('LButton.quiet', ["label: 'Show all'", 'onPressed: open'])}',
    ]),
  ),
]);
