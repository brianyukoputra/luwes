import 'package:flutter/widgets.dart';
import 'package:luwes/luwes.dart';

import '../home.dart';
import '../settings.dart';
import 'actions.dart';
import 'app.dart';
import 'feedback.dart';
import 'forms.dart';
import 'icons_screen.dart';
import 'layout.dart';
import 'lists.dart';
import 'part.dart';
import 'part_screen.dart';
import 'sheets.dart';

/// Every component, in groups.
final List<PartGroup> catalog = [
  layoutParts,
  actionParts,
  listParts,
  formParts,
  feedbackParts,
  sheetParts,
  appParts,
];

/// Lists every component. Each one opens with its cases, options and code.
class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  static final List<Part> _all = [for (final group in catalog) ...group.parts];

  static Route<void> _open(int index) => LPageRoute(
    builder: (context) => PartScreen(
      _all[index],
      next: index + 1 == _all.length
          ? null
          : () => Navigator.of(context).pushReplacement(_open(index + 1)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    void go(Route<void> route) => Navigator.of(context).push(route);
    return LScreen(
      title: 'Luwes',
      header: Text(
        'A UI library for one-handed Flutter apps. Open a component to try '
        'its cases and options.',
        style: theme.type.body.copyWith(color: theme.colors.inkMuted),
      ),
      tools: [
        LTool(
          label: 'Look',
          icon: LIcons.settings,
          onPressed: () => showLook(context),
        ),
      ],
      primary: LButton(
        label: 'Example app',
        icon: LIcons.play,
        onPressed: () => go(LPageRoute(builder: (_) => const HomeScreen())),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(LSpace.s4, 0, LSpace.s4, LSpace.s4),
        children: [
          for (final group in catalog) ...[
            LGroup(
              title: group.title,
              children: [
                for (final part in group.parts)
                  LRow(
                    title: part.name,
                    subtitle: part.about,
                    chevron: true,
                    onPressed: () => go(_open(_all.indexOf(part))),
                  ),
                if (group == catalog.last)
                  LRow(
                    title: 'LIcons',
                    subtitle: '${LIcons.all.length} line icons.',
                    chevron: true,
                    onPressed: () =>
                        go(LPageRoute(builder: (_) => const IconsScreen())),
                  ),
              ],
            ),
            const SizedBox(height: LSpace.s5),
          ],
        ],
      ),
    );
  }
}
