import 'package:flutter/widgets.dart';
import 'package:luwes/luwes.dart';

import 'part.dart';
import 'small_screen.dart';

const _places = [
  ('Invoices', LIcons.receipt, 'receipt'),
  ('Clients', LIcons.person, 'person'),
  ('Calendar', LIcons.calendar, 'calendar'),
  ('Reports', LIcons.chart, 'chart'),
  ('Settings', LIcons.settings, 'settings'),
];

final layoutParts = PartGroup('Layout', [
  Part(
    name: 'LScreen',
    about: 'The frame of a screen: read at the top, tap at the bottom.',
    options: const [
      Words('title', 'What the screen is about', 'Invoices'),
      Words('status', 'A short note on the far side of the bar'),
      Flag('header', 'More to read under the title', start: true),
      Amount('tools', 'Up to two small actions', 1, max: 2),
      Flag('primary', 'The main action, closest to the thumb', start: true),
      Flag('bar', 'The main navigation', start: true),
      Flag(
        'showBack',
        'Adds Back when there is a screen to go back to',
        start: true,
      ),
      Note('body', 'The content. It scrolls between the title and the dock.'),
    ],
    cases: const [
      Case('Main screen', 'One of the places in the navigation.'),
      Case('Detail', 'Opened from a list. Back sits near the thumb.', {
        'title': 'Jasmine Clinic',
        'bar': false,
      }),
      Case('Form', 'One thing to finish, so there is no navigation.', {
        'title': 'New client',
        'header': false,
        'tools': 0,
        'bar': false,
      }),
      Case('Reading', 'Only text, so Back is all it needs.', {
        'title': 'Terms',
        'header': false,
        'tools': 0,
        'primary': false,
        'bar': false,
      }),
    ],
    show: (context, v) =>
        SmallScreen(opened: !v.on('bar'), child: sampleScreen(v)),
    code: (v) => call('LScreen', [
      arg('title', quote(v.text('title'))),
      if (v.on('header')) 'header: Text(sum)',
      if (v.number('tools') > 0)
        'tools: ${items(['LTool.filter(onPressed: filter)', 'LTool.search(onPressed: search)'].sublist(0, v.number('tools')))}',
      if (v.on('primary'))
        'primary: ${call('LButton', ["label: 'New'", 'icon: LIcons.plus', 'onPressed: create'])}',
      if (v.on('bar'))
        'bar: ${call('LBar', ['items: places', 'current: 0', 'onSelect: go'])}',
      arg('status', v.quoted('status')),
      if (!v.on('showBack')) 'showBack: false',
      'body: ListView(children: rows)',
    ]),
    why:
        'Moving controls toward the thumb improves reach on a 5.9 inch phone. '
        'Buschek, Hackenschmied & Alt, 2017.',
  ),
  Part(
    name: 'LBar',
    about: 'The main navigation, always visible, with a word under each icon.',
    options: const [
      Amount('items', 'Two to five places, most used first', 4, min: 2, max: 5),
      Amount('current', 'Index of the place on screen', 0, max: 4),
      Amount(
        'count',
        'On an LBarItem: how many things wait there',
        0,
        max: 120,
      ),
      Note('onSelect', 'Called with the index of the pressed place.'),
    ],
    cases: const [
      Case('Four places', 'Three or four places work best.'),
      Case('Two places', 'A small app.', {'items': 2}),
      Case('Five places', 'The most that fits on a phone.', {'items': 5}),
      Case('Something waits', 'A number on the icon.', {'count': 3}),
      Case('Many wait', 'Above 99 it stops counting.', {'count': 120}),
    ],
    show: (context, v) => LBar(
      items: [
        for (final (i, (label, icon, _))
            in _places.take(v.number('items')).indexed)
          LBarItem(label, icon, count: i == 0 ? v.number('count') : 0),
      ],
      current: _current(v),
      onSelect: (index) => v.set('current', index),
    ),
    code: (v) => call('LBar', [
      'items: ${items([for (final (i, (label, _, icon)) in _places.take(v.number('items')).indexed) "LBarItem('$label', LIcons.$icon${i == 0 && v.number('count') > 0 ? ', count: ${v.number('count')}' : ''})"], constant: true)}',
      'current: ${_current(v)}',
      'onSelect: go',
    ]),
    why:
        'On phones, people used a partly visible menu in 86% of cases and a '
        'hidden one in 57%. Pernice & Budiu, 2016.',
  ),
  Part(
    name: 'LTool',
    about: 'A small action beside the main button of a screen.',
    options: const [
      Pick('constructor', 'Three are ready, with their own word and icon', [
        '.search',
        '.filter',
        '.back',
        'LTool',
      ]),
      Words('label', 'One word under the icon'),
      Flag('onPressed', 'Called on a press. Null disables it', start: true),
      Note('icon', 'Often one of LIcons. Only for LTool itself.'),
    ],
    cases: const [
      Case('Search', 'Finds something in a long list.'),
      Case('Filter', 'Narrows a list.', {'constructor': '.filter'}),
      Case('Your own', 'Any other small action.', {
        'constructor': 'LTool',
        'label': 'More',
      }),
      Case('Not now', 'Visible, but there is nothing to do yet.', {
        'onPressed': false,
      }),
    ],
    show: (context, v) {
      final press = v.on('onPressed') ? () {} : null;
      final label = v.maybe('label');
      return switch (v.text('constructor')) {
        '.search' => LTool.search(label: label, onPressed: press),
        '.filter' => LTool.filter(label: label, onPressed: press),
        '.back' => LTool.back(label: label, onPressed: press),
        _ => LTool(label: label ?? 'More', icon: LIcons.more, onPressed: press),
      };
    },
    code: (v) {
      final own = v.text('constructor') == 'LTool';
      return call(own ? 'LTool' : 'LTool${v.text('constructor')}', [
        arg('label', v.quoted('label') ?? (own ? "'More'" : null)),
        if (own) 'icon: LIcons.more',
        'onPressed: ${v.on('onPressed') ? 'open' : 'null'}',
      ]);
    },
    why:
        'Icons without words do much worse the first time people see them. '
        'Wiedenbeck, 1999.',
  ),
]);

int _current(Values v) => v.number('current').clamp(0, v.number('items') - 1);

/// A list of invoices in the frame that [v] describes.
Widget sampleScreen(Values v) => Builder(
  builder: (context) {
    final theme = Luwes.of(context);
    return LScreen(
      title: v.text('title'),
      header: v.on('header')
          ? Text(
              r'$18,450',
              style: theme.type.figure.copyWith(color: theme.colors.ink),
            )
          : null,
      tools: [
        LTool.filter(onPressed: () {}),
        LTool.search(onPressed: () {}),
      ].sublist(0, v.number('tools')),
      primary: v.on('primary')
          ? LButton(label: 'New', icon: LIcons.plus, onPressed: () {})
          : null,
      bar: v.on('bar')
          ? LBar(
              items: [
                for (final (label, icon, _) in _places.take(4))
                  LBarItem(label, icon),
              ],
              current: 0,
              onSelect: (_) {},
            )
          : null,
      status: v.maybe('status'),
      showBack: v.on('showBack'),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: LSpace.s4),
        children: [
          LGroup(
            children: [
              for (final (client, note, amount) in const [
                ('Lantern Studio', 'Due tomorrow', r'$6,500'),
                ('Jasmine Clinic', 'Due January 12', r'$4,250'),
                ('Daylight Store', 'Seen 2 days ago', r'$3,900'),
                ('Harbor Library', 'Sent yesterday', r'$2,300'),
                ('Copper Garage', 'Sent 3 days ago', r'$1,500'),
              ])
                LRow(title: client, subtitle: note, value: amount),
            ],
          ),
        ],
      ),
    );
  },
);
