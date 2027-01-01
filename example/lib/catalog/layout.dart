import 'package:luwes/luwes.dart';

import 'part.dart';
import 'sample.dart';

final layoutParts = PartGroup('Layout', [
  Part(
    name: 'LScreen',
    about: 'The frame of a screen: read at the top, tap at the bottom.',
    place: Place.screen,
    options: frameOptions,
    cases: const [mainScreen, detailScreen, formScreen, readingScreen],
    show: (context, v) => SampleApp(v),
    code: (v) {
      final body = v.text('body');
      final tools = body == 'list'
          ? [
              'LTool.filter(onPressed: filter)',
              'LTool.search(onPressed: search)',
            ]
          : [
              call('LTool', [
                "label: 'Star'",
                'icon: LIcons.star',
                'onPressed: star',
              ]),
              call('LTool', [
                "label: 'Larger'",
                'icon: LIcons.plus',
                'onPressed: enlarge',
              ]),
            ];
      return call('LScreen', [
        arg('title', quote(v.text('title'))),
        if (v.on('header')) 'header: Text(sum)',
        if (v.number('tools') > 0)
          'tools: ${items(tools.sublist(0, v.number('tools')))}',
        if (v.on('primary'))
          'primary: ${call('LButton', switch (body) {
            'list' => ["label: 'New'", 'icon: LIcons.plus', 'onPressed: create'],
            'details' => ["label: 'Remind'", 'icon: LIcons.bell', 'onPressed: remind'],
            'fields' => ["label: 'Save client'", 'onPressed: submit'],
            _ => ["label: 'Agree'", 'onPressed: agree'],
          })}',
        if (v.on('bar'))
          'bar: ${call('LBar', ['items: places', 'current: 0', 'onSelect: go'])}',
        arg('status', v.quoted('status')),
        if (!v.on('showBack')) 'showBack: false',
        'body: ListView(children: ${switch (body) {
          'list' => 'rows',
          'text' => 'paragraphs',
          _ => body,
        }})',
      ]);
    },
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
            in places.take(v.number('items')).indexed)
          LBarItem(label, icon, count: i == 0 ? v.number('count') : 0),
      ],
      current: _current(v),
      onSelect: (index) => v.change('current', index, call: 'onSelect'),
    ),
    code: (v) => call('LBar', [
      'items: ${items([for (final (i, (label, _, icon)) in places.take(v.number('items')).indexed) "LBarItem('$label', LIcons.$icon${i == 0 && v.number('count') > 0 ? ', count: ${v.number('count')}' : ''})"], constant: true)}',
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
      final press = v.callback('onPressed');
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
