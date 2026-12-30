import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'bar.dart';
import 'scope.dart';
import 'tokens.dart';
import 'undo.dart';

/// The frame of a screen: the top is for reading, the bottom is for tapping.
///
/// The title and [header] sit at the top, [body] fills the middle, and every
/// control sits in a dock at the bottom, on the side of the holding hand.
///
/// Moving controls toward the thumb improved reach on a 5.9 inch screen and
/// felt more comfortable (Buschek, Hackenschmied & Alt 2017,
/// https://doi.org/10.1007/978-3-319-67687-6_13). The main content stays in
/// the middle, where people prefer to look and touch (Hoober 2017).
///
/// ```dart
/// LScreen(
///   title: 'Invoices',
///   tools: [LTool.search(onPressed: search)],
///   primary: LButton(label: 'New invoice', onPressed: create),
///   bar: LBar(items: items, current: 0, onSelect: go),
///   body: ListView(children: rows),
/// )
/// ```
class LScreen extends StatelessWidget {
  /// Creates a screen.
  const LScreen({
    super.key,
    required this.title,
    this.header,
    required this.body,
    this.tools = const [],
    this.primary,
    this.bar,
    this.status,
    this.showBack = true,
  });

  /// What this screen is about.
  final String title;

  /// More to read under the title, such as a total.
  final Widget? header;

  /// The content.
  final Widget body;

  /// Up to two small actions.
  final List<LTool> tools;

  /// The main action, closest to the thumb.
  final Widget? primary;

  /// The main navigation. Leave it out on screens that open from another one.
  final LBar? bar;

  /// A short note on the far side of the bar, such as "Saved 9:41". It hides
  /// when there is no room.
  final String? status;

  /// Whether to add a back tool when there is a screen to go back to.
  final bool showBack;

  /// Below this height the title gets smaller and the dock is one row.
  static const double _short = 480;

  @override
  Widget build(BuildContext context) {
    assert(tools.length <= 2, 'Use at most two tools beside the button.');
    final theme = Luwes.of(context);
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    final short = media.size.height < _short;
    final dark = theme.colors.surface.computeLuminance() < 0.5;
    final canGoBack = showBack && (ModalRoute.canPopOf(context) ?? false);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: ColoredBox(
        color: theme.colors.surface,
        child: DefaultTextStyle(
          style: theme.type.body.copyWith(color: theme.colors.ink),
          child: IconTheme(
            data: IconThemeData(color: theme.colors.ink, size: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _readable(
                  media,
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      LSpace.s4,
                      media.padding.top + (short ? LSpace.s3 : LSpace.s5),
                      LSpace.s4,
                      LSpace.s3,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: LSpace.s1,
                      children: [
                        Semantics(
                          header: true,
                          namesRoute: true,
                          child: Text(
                            title,
                            style:
                                (short ? theme.type.heading : theme.type.title)
                                    .copyWith(color: theme.colors.ink),
                          ),
                        ),
                        ?header,
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: MediaQuery(
                    data: media.copyWith(
                      padding: media.padding.copyWith(top: 0, bottom: 0),
                      viewPadding: media.viewPadding.copyWith(
                        top: 0,
                        bottom: 0,
                      ),
                      viewInsets: media.viewInsets.copyWith(bottom: 0),
                    ),
                    child: Stack(
                      children: [
                        Positioned.fill(child: _readable(media, body)),
                        const Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: LMessageHost(),
                        ),
                      ],
                    ),
                  ),
                ),
                _Dock(
                  tools: [
                    if (canGoBack)
                      LTool.back(onPressed: () => Navigator.maybePop(context)),
                    ...tools,
                  ],
                  primary: primary,
                  // The keyboard needs the room more than navigation does.
                  bar: keyboard > 0 ? null : bar,
                  status: status,
                  oneRow: short,
                  inset: keyboard > 0 ? keyboard : media.padding.bottom,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Keeps lines short enough to read on wide screens, and clear of notches.
  static Widget _readable(MediaQueryData media, Widget child) => Padding(
    padding: EdgeInsets.only(
      left: media.padding.left,
      right: media.padding.right,
    ),
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: SizedBox(width: double.infinity, child: child),
      ),
    ),
  );
}

/// The controls at the bottom of a screen.
class _Dock extends StatelessWidget {
  const _Dock({
    required this.tools,
    required this.primary,
    required this.bar,
    required this.status,
    required this.oneRow,
    required this.inset,
  });

  final List<Widget> tools;
  final Widget? primary;
  final LBar? bar;
  final String? status;
  final bool oneRow;
  final double inset;

  @override
  Widget build(BuildContext context) {
    final primary = this.primary, bar = this.bar, status = this.status;
    if (tools.isEmpty && primary == null && bar == null) {
      return SizedBox(height: inset);
    }
    final theme = Luwes.of(context);
    final colors = theme.colors;
    final right = Luwes.handOf(context) == LHand.right;
    // Lays children out toward the hand, whatever the reading direction is.
    final toward = right ? TextDirection.ltr : TextDirection.rtl;
    final toolWidth = IconTab.widthOf(context);
    // The least room a main button needs for its label.
    final least = Luwes.densityOf(context) == LDensity.walking ? 250.0 : 170.0;

    // Keeps the reading order while the layout flips.
    Widget row(List<Widget> children) => Semantics(
      container: true,
      explicitChildNodes: true,
      child: Row(
        textDirection: toward,
        mainAxisAlignment: MainAxisAlignment.end,
        spacing: LSpace.s2,
        children: [
          for (final (i, child) in children.indexed)
            if (child is Flexible)
              Flexible(
                flex: child.flex,
                fit: child.fit,
                child: _ordered(i, child.child),
              )
            else
              _ordered(i, child),
        ],
      ),
    );

    final button = primary == null
        ? null
        : Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: least,
                // A wider button would push the tools out of reach.
                maxWidth: math.max(least, tools.length > 1 ? 210 : 280),
                minHeight: LTarget.edge,
              ),
              child: primary,
            ),
          );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceRaised,
        border: Border(top: BorderSide(color: colors.line)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          LSpace.s4 + MediaQuery.paddingOf(context).left,
          LSpace.s3,
          LSpace.s4 + MediaQuery.paddingOf(context).right,
          LSpace.s3 + inset,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            if (oneRow) {
              final used =
                  tools.length * (toolWidth + LSpace.s2) +
                  (button == null ? 0 : least + LSpace.s2);
              return row([
                if (bar != null)
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: math.max(0, width - used),
                    ),
                    child: bar,
                  ),
                ...tools,
                ?button,
              ]);
            }
            final beside = width - tools.length * (toolWidth + LSpace.s2);
            final stacked =
                button != null && tools.isNotEmpty && beside < least - 20;
            final barWidth = bar == null
                ? 0.0
                : bar.items.length * (toolWidth + LSpace.s1);
            return Column(
              mainAxisSize: MainAxisSize.min,
              spacing: LSpace.s2,
              children: [
                if (stacked) row(tools),
                if (stacked || tools.isNotEmpty || button != null)
                  row([if (!stacked) ...tools, ?button]),
                if (bar != null)
                  row([
                    if (status != null && width - barWidth >= 72)
                      Expanded(
                        child: Text(
                          status,
                          textAlign: right ? TextAlign.left : TextAlign.right,
                          style: theme.type.caption.copyWith(
                            color: colors.inkMuted,
                          ),
                        ),
                      ),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: width),
                      child: bar,
                    ),
                  ]),
              ],
            );
          },
        ),
      ),
    );
  }

  static Widget _ordered(int index, Widget child) =>
      Semantics(sortKey: OrdinalSortKey(index.toDouble()), child: child);
}
