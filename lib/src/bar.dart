import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'icons.dart';
import 'pressable.dart';
import 'scope.dart';
import 'stripes.dart';
import 'tokens.dart';

/// One destination in an [LBar].
@immutable
class LBarItem {
  /// Creates a destination.
  const LBarItem(this.label, this.icon, {this.count = 0});

  /// One word under the icon.
  final String label;

  /// Often one of [LIcons].
  final Widget icon;

  /// How many things wait there. Above 0 it shows on the icon.
  final int count;
}

/// The main navigation: always visible, with a label under every icon.
///
/// The first item sits closest to the thumb. The order flips with the hand,
/// while screen readers and the keyboard keep the order of [items].
///
/// On phones, partly visible navigation was used in 86% of cases and hidden
/// navigation in 57% (Pernice & Budiu 2016,
/// https://www.nngroup.com/articles/hamburger-menus/).
class LBar extends StatelessWidget {
  /// Creates a bar with two to five destinations. Three or four work best.
  const LBar({
    super.key,
    required this.items,
    required this.current,
    required this.onSelect,
  });

  /// The destinations, most used first.
  final List<LBarItem> items;

  /// Index of the destination on screen.
  final int current;

  /// Called with the index of the pressed destination.
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    assert(items.length >= 2 && items.length <= 5, 'Use 2 to 5 items.');
    assert(current >= 0 && current < items.length);
    final right = Luwes.handOf(context) == LHand.right;
    return FocusTraversalGroup(
      policy: WidgetOrderTraversalPolicy(),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: right ? TextDirection.rtl : TextDirection.ltr,
          spacing: LSpace.s1,
          children: [
            for (final (i, item) in items.indexed)
              Flexible(
                child: Semantics(
                  sortKey: OrdinalSortKey(i.toDouble()),
                  child: IconTab(
                    label: item.label,
                    icon: item.icon,
                    count: item.count,
                    selected: i == current,
                    onPressed: () => onSelect(i),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// An icon over a one-word label, 72 x 64. Used by [LBar] and [LTool].
class IconTab extends StatelessWidget {
  /// Creates a tab. A null [selected] makes it a plain, outlined button.
  const IconTab({
    super.key,
    required this.label,
    required this.icon,
    this.selected,
    this.count = 0,
    required this.onPressed,
  });

  /// One word.
  final String label;

  /// Drawn above the label.
  final Widget icon;

  /// Whether this is the current one of a group.
  final bool? selected;

  /// Shown on the icon when above 0.
  final int count;

  /// Called on a press.
  final VoidCallback? onPressed;

  /// Its width, unless there is less room.
  static double widthOf(BuildContext context) =>
      Luwes.densityOf(context) == LDensity.walking ? 96 : 72;

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    final colors = theme.colors;
    final walking = Luwes.densityOf(context) == LDensity.walking;
    final outlined = selected == null, active = selected ?? false;
    final corners = outlined
        ? BorderRadius.circular(LRadius.regular)
        : Luwes.cornersOf(context);
    final on = onPressed == null
        ? colors.inkMuted
        : active
        ? colors.onActive
        : outlined
        ? colors.ink
        : colors.inkMuted;
    final rest = active
        ? colors.active
        : outlined
        ? colors.surfaceRaised
        : colors.surfaceRaised.withValues(alpha: 0);
    return SizedBox(
      width: widthOf(context),
      child: LPressable(
        onPressed: onPressed,
        label: count > 0 ? '$label, $count' : null,
        selected: selected,
        haptic: outlined ? LHaptic.press : LHaptic.selection,
        corners: corners,
        minWidth: 0,
        minHeight: walking ? LTarget.walking : LTarget.edge,
        builder: (context, state) {
          final touched = state.press > 0 || state.hovered;
          return AnimatedContainer(
            duration: lessMotion(context) || state.press > 0
                ? Duration.zero
                : LTiming.release,
            decoration: BoxDecoration(
              borderRadius: corners,
              color: touched && !active ? colors.surfaceSunken : rest,
              border: outlined
                  ? Border.all(width: 2, color: colors.lineStrong)
                  : active && state.press > 0
                  ? Border.all(width: 4, color: colors.onActive)
                  : null,
            ),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            // Labels under icons have a fixed width, so they grow less.
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: LSpace.s1,
                children: [
                  IconTheme.merge(
                    data: IconThemeData(color: on, size: walking ? 30 : 24),
                    child: count > 0 ? _Counted(count, icon) : icon,
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.type.tab.copyWith(
                      color: on,
                      fontSize: walking ? 16 : null,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// An icon with a number on its corner.
class _Counted extends StatelessWidget {
  const _Counted(this.count, this.icon);

  final int count;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        icon,
        PositionedDirectional(
          start: 13,
          top: -7,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colors.danger,
              borderRadius: BorderRadius.circular(10),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                child: Text(
                  count > 99 ? '99+' : '$count',
                  textAlign: TextAlign.center,
                  style: theme.type.tab.copyWith(color: theme.colors.onDanger),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A small action beside the main button of an [LScreen], such as search.
class LTool extends StatelessWidget {
  /// Creates a tool with its own word and icon.
  const LTool({
    super.key,
    required String this.label,
    required Widget this.icon,
    required this.onPressed,
  }) : _kind = null;

  /// Finds something.
  const LTool.search({super.key, required this.onPressed, this.label})
    : icon = null,
      _kind = _Tool.search;

  /// Narrows a list.
  const LTool.filter({super.key, required this.onPressed, this.label})
    : icon = null,
      _kind = _Tool.filter;

  /// Goes to the previous screen. [LScreen] adds this one by itself.
  const LTool.back({super.key, required this.onPressed, this.label})
    : icon = null,
      _kind = _Tool.back;

  /// One word under the icon.
  final String? label;

  /// Often one of [LIcons].
  final Widget? icon;

  /// Called on a press. Null disables the tool.
  final VoidCallback? onPressed;

  final _Tool? _kind;

  @override
  Widget build(BuildContext context) {
    final strings = Luwes.stringsOf(context);
    final (word, drawing) = switch (_kind) {
      _Tool.search => (strings.search, LIcons.search),
      _Tool.filter => (strings.filter, LIcons.filter),
      _Tool.back => (strings.back, LIcons.back),
      null => (label!, icon!),
    };
    return IconTab(label: label ?? word, icon: drawing, onPressed: onPressed);
  }
}

enum _Tool { search, filter, back }
