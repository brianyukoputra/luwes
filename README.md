# Luwes

A Flutter UI library for comfortable one-handed use. Every default comes from
published research, and the strength of that evidence is stated.

*Luwes* is Indonesian for graceful, never stiff, and easy to adapt.

| Right hand | Left hand, own theme | Form | Undo |
| --- | --- | --- | --- |
| ![A list of invoices with its buttons at the bottom right](doc/images/invoices.png) | ![The same screen mirrored, in a dark theme](doc/images/left-hand.png) | ![A form with one field that needs more digits](doc/images/form.png) | ![A bar that offers to undo a deletion](doc/images/undo.png) |

**Status:** first version, not on pub.dev yet. It has widget tests, but has not
been tried on a real phone yet.

## What is different

- **The top is for reading, the bottom is for tapping.** `LScreen` keeps the
  title up and puts every control in a dock at the bottom.
- **It follows the hand.** Pass `LHand.left` or `LHand.right`: buttons, tabs and
  the rounder corner move to that side. Screen readers keep one order.
- **Targets are 9.2 mm, not 40 pixels.** `LDensity.walking` makes them 14 mm for
  apps used on the move.
- **Buttons answer on the next frame,** also inside a scrolling list, and show
  the progress of the future they start.
- **No Material and no Cupertino.** It only needs `package:flutter/widgets.dart`,
  so it fits next to either one.

## Start

An app that uses only Luwes:

```dart
import 'package:flutter/widgets.dart';
import 'package:luwes/luwes.dart';

void main() => runApp(
  const LuwesApp(title: 'Invoices', hand: LHand.right, home: InvoicesScreen()),
);

class InvoicesScreen extends StatelessWidget {
  const InvoicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LScreen(
      title: 'Invoices',
      tools: [LTool.search(onPressed: () {})],
      primary: LButton(
        label: 'New invoice',
        icon: LIcons.plus,
        onPressed: () {},
      ),
      body: ListView(
        padding: const EdgeInsets.all(LSpace.s4),
        children: [
          LGroup(
            title: 'Unpaid',
            children: [
              LRow(
                title: 'Lantern Studio',
                subtitle: 'Due tomorrow',
                value: r'$6,500',
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}
```

In an app that already uses Material or Cupertino, put `Luwes` above the
navigator and use the components anywhere:

```dart
MaterialApp(
  builder: (context, child) => Luwes(hand: savedHand, child: child!),
  home: const HomeScreen(),
)
```

## Components

| For | Use |
| --- | --- |
| Layout | `LScreen`, `LBar`, `LTool` |
| Actions | `LButton`, `LIconButton`, `LFan`, `showLActions` |
| Lists | `LGroup`, `LRow`, `LAvatar`, `LBadge`, `LEmpty` |
| Input | `LForm`, `LField`, `LSwitch`, `LCheck`, `LChoice`, `LSegments`, `LChip`, `LStepper`, `LSlider` |
| Feedback | `LUndo`, `LProgress`, `LNotice`, `LSkeleton` |
| Over the screen | `showLSheet`, `showLConfirm` |
| App | `LuwesApp`, `LPageRoute`, `LPage`, `Luwes` |
| Look | `LTheme`, `LColors`, `LType`, `LIcons` |
| Checking | `LAudit` |

## Try them

The [example](example) is a catalog of every component. Pick a case, press it to
see what it calls, change the options, and copy the code that makes the same
thing. It also holds the small invoice app from the pictures above.

| Every component | Cases and options | Code |
| --- | --- | --- |
| ![A list of components in groups](doc/images/catalog.png) | ![A button with its cases and options below it](doc/images/component.png) | ![The Dart code of that button](doc/images/code.png) |

```sh
cd example
flutter run
```

## Your own colors

Four colors are enough. The rest is derived so that text keeps a contrast of
4.5:1 and borders keep 3:1:

```dart
LTheme(
  surface: const Color(0xFFEEF5F7),
  ink: const Color(0xFF0C2A36),
  action: const Color(0xFF0B5A78),
  active: const Color(0xFFFF9C78),
)
```

In debug mode a theme refuses pairs that are hard to read, and names each one
with its measured contrast.

## Check any app

`LAudit` draws over a running app what is hard to press with one hand. It works
without any other part of Luwes:

```dart
void main() => runApp(const LAudit(child: MyApp()));
```

Targets under 9.2 mm get an outline with their size. Targets out of easy reach
get a dashed one.

## Other languages

Components show a few words on their own, such as "Undo" and "Looks right".
Replace them with `LStrings`:

```dart
Luwes(
  strings: const LStrings(undo: 'Urungkan', looksRight: 'Sudah benar'),
  child: app,
)
```

## Evidence

[doc/evidence.md](doc/evidence.md) lists every default with its study, and says
where the evidence is weak or conflicting.

## License

MIT. The bundled font, Plus Jakarta Sans, has its own license in
[fonts/OFL.txt](fonts/OFL.txt). So does the code font of the example, in
[example/fonts/OFL.txt](example/fonts/OFL.txt).
