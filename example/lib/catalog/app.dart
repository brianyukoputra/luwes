import 'package:flutter/widgets.dart';
import 'package:luwes/luwes.dart';

import '../settings.dart';
import 'part.dart';
import 'sample.dart';

final appParts = PartGroup('App', [
  Part(
    name: 'LuwesApp',
    about: 'An app that uses only Luwes, and the settings for all of it.',
    place: Place.screen,
    options: const [
      Pick('theme', 'Colors and text styles. Spice if you leave it out', [
        'Spice',
        'Sea',
        'Garden',
        'Night market',
      ]),
      Pick('hand', 'The hand that holds the phone', ['right', 'left']),
      Pick('density', 'Touch targets of 9.2 or 14 mm', ['regular', 'walking']),
      Flag('strings', 'Words components show themselves, here in Spanish'),
      Note('title', 'Names the app in the task switcher.'),
      Note('darkTheme', 'Used while the phone is dark.'),
      Note('home, routes, onGenerateRoute', 'The screens.'),
      Note('LuwesApp.router', 'Takes a routerConfig, such as go_router.'),
      Note('locale, localizationsDelegates, supportedLocales', 'Languages.'),
      Note(
        'Luwes',
        'The same settings for part of an app, or inside a MaterialApp.',
      ),
    ],
    cases: const [
      Case('Default', 'Spice, for the right hand.'),
      Case('Left hand', 'Every control moves to the other side.', {
        'hand': 'left',
      }),
      Case('While walking', 'Larger targets keep errors low.', {
        'density': 'walking',
      }),
      Case('Your brand', 'Another theme changes every component.', {
        'theme': 'Night market',
      }),
      Case('Translated', 'Your own words for Filter, Search and Back.', {
        'strings': true,
      }),
    ],
    show: (context, v) => Luwes(
      theme: _look(v)?.theme,
      hand: LHand.values.byName(v.text('hand')),
      density: LDensity.values.byName(v.text('density')),
      strings: v.on('strings')
          ? const LStrings(back: 'Atrás', filter: 'Filtrar', search: 'Buscar')
          : const LStrings(),
      child: SampleApp(Values(frameOptions)),
    ),
    code: (v) =>
        'void main() => ${call('runApp', [
          call('LuwesApp', [
            "title: 'Invoices'",
            if (_look(v) case final look?) 'theme: ${look.name}',
            if (v.text('hand') != 'right') 'hand: LHand.left',
            if (v.text('density') != 'regular') 'density: LDensity.walking',
            if (v.on('strings')) 'strings: ${call('const LStrings', ["back: 'Atrás'", "filter: 'Filtrar'", "search: 'Buscar'"])}',
            'home: const HomeScreen()',
          ]),
        ])};',
    why:
        'Of people using one hand, 67% tap with the right thumb and 33% with '
        'the left. Hoober, 2013. While walking, only 14 mm buttons keep '
        'errors low. Conradi, Busch & Alexander, 2015.',
  ),
  Part(
    name: 'LAudit',
    about: 'Draws over any Flutter app what is hard to press with one hand.',
    options: const [
      Note('enabled', 'Whether it shows. It only works in debug mode.'),
      Note('hand', 'The hand the reach is drawn for.'),
      Note('showReach', 'Whether the arcs of the thumb show.'),
      Note('child', 'The app, also one without Luwes.'),
    ],
    cases: const [
      Case(
        'Whole app',
        'Turn it on above. A red line marks what is smaller than 9.2 mm, a '
            'dashed one what is out of easy reach.',
      ),
    ],
    idle: (_) => 'Turn it on to see it over this page.',
    show: (context, v) {
      final scope = SettingsScope.of(context);
      return LGroup(
        children: [
          LSwitch(
            label: 'Draw it over this app',
            value: scope.settings.audit,
            onChanged: (on) => scope.change(scope.settings.copyWith(audit: on)),
          ),
        ],
      );
    },
    code: (v) =>
        'void main() => ${call('runApp', ['const LAudit(child: MyApp())'])};',
    why:
        'The arcs are a simple drawing, not a measurement. For a measured '
        'model see Bergström-Lehtovirta & Oulasvirta, 2014.',
  ),
  Part(
    name: 'LTheme',
    about: 'Four colors of your brand. Everything else is worked out.',
    options: const [
      Words('surface', 'The background', 'EEF5F7'),
      Words('ink', 'Text and icons', '0C2A36'),
      Words('action', 'The main button', '0B5A78'),
      Words('active', 'What is chosen or on', 'FF9C78'),
      Note('onAction, onActive', 'Text on those colors, if you choose it.'),
      Note('type', 'An LType with your own font.'),
      Note('haptics', 'Whether a press can be felt.'),
      Note('LTheme.raw', 'Takes every color as given.'),
    ],
    cases: const [
      Case('Sea', 'Blue on light gray.'),
      Case('Garden', 'Plum with fresh green.', {
        'surface': 'F6F3F7',
        'ink': '2A1631',
        'action': '6A1F5C',
        'active': 'BFE04A',
      }),
      Case('Night market', 'A dark one works the same way.', {
        'surface': '15122A',
        'ink': 'F3EFFF',
        'action': 'FFB3D6',
        'active': '43E0C0',
      }),
      Case('Hard to read', 'In debug mode it tells you what is wrong.', {
        'surface': 'FFFFFF',
        'ink': 'A9B4B8',
      }),
    ],
    idle: (v) => _themeOf(v).$1 == null ? onlyToRead(v) : pressIt(v),
    show: (context, v) => _LiveTheme(v),
    code: (v) => call('LTheme', [
      for (final name in _themeColors)
        '$name: const Color(0xFF${_hex(v, name)})',
    ]),
    why:
        'Text keeps a contrast of at least 4.5 to 1 and borders 3 to 1, '
        'whatever colors you pick.',
  ),
]);

const _themeColors = ['surface', 'ink', 'action', 'active'];

Look? _look(Values v) => Look.values
    .where((look) => look.theme != null && look.label == v.text('theme'))
    .firstOrNull;

/// The typed color, or black while it is not a color yet.
String _hex(Values v, String name) {
  final text = v.text(name).replaceAll('#', '').toUpperCase();
  return RegExp(r'^[0-9A-F]{6}$').hasMatch(text) ? text : '000000';
}

/// The theme of the typed colors, or what is hard to read in it.
(LTheme?, List<String>) _themeOf(Values v) {
  final [surface, ink, action, active] = [
    for (final name in _themeColors)
      Color(int.parse('FF${_hex(v, name)}', radix: 16)),
  ];
  try {
    final theme = LTheme(
      surface: surface,
      ink: ink,
      action: action,
      active: active,
    );
    return (theme, const []);
  } on AssertionError catch (error) {
    final lines = '${error.message}'.split('\n');
    return (
      null,
      [
        for (final line in lines)
          if (line.contains(':1')) line,
      ],
    );
  }
}

class _LiveTheme extends StatefulWidget {
  const _LiveTheme(this.values);

  final Values values;

  @override
  State<_LiveTheme> createState() => _LiveThemeState();
}

class _LiveThemeState extends State<_LiveTheme> {
  bool _unpaid = true;

  @override
  Widget build(BuildContext context) {
    final v = widget.values;
    final (theme, problems) = _themeOf(v);
    if (theme == null) {
      final more = problems.length - 3;
      return LNotice(
        title: 'These colors are hard to read together',
        message: [
          ...problems.take(3),
          if (more > 0) 'and $more more pairs',
        ].join('\n'),
        tone: LTone.danger,
      );
    }
    return Luwes(
      theme: theme,
      hand: Luwes.handOf(context),
      child: Builder(
        builder: (context) => DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colors.surface,
            borderRadius: Luwes.cornersOf(context),
          ),
          child: Padding(
            padding: const EdgeInsets.all(LSpace.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: LSpace.s3,
              children: [
                Text(
                  r'$18,450',
                  style: theme.type.title.copyWith(color: theme.colors.ink),
                ),
                Wrap(
                  spacing: LSpace.s2,
                  runSpacing: LSpace.s2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    LButton(
                      label: 'Send',
                      onPressed: () => v.called('onPressed() of Send'),
                    ),
                    LButton.quiet(
                      label: 'Later',
                      onPressed: () => v.called('onPressed() of Later'),
                    ),
                    LChip(
                      label: 'Unpaid',
                      selected: _unpaid,
                      onChanged: (on) {
                        setState(() => _unpaid = on);
                        v.called('onChanged($on)');
                      },
                    ),
                    const LBadge('Paid', tone: LTone.success),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
