import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'pressable.dart';
import 'scope.dart';
import 'tokens.dart';

/// The two drops that show where selected text begins and ends.
class LSelectionHandles extends TextSelectionControls
    with TextSelectionHandleControls {
  /// Creates handles in [color].
  LSelectionHandles(this.color);

  /// Fill of the handles.
  final Color color;

  static const double _size = 24;

  // The text field drops its handles whenever it gets different controls, so
  // two sets in the same color have to be equal.
  @override
  bool operator ==(Object other) =>
      other is LSelectionHandles && other.color == color;

  @override
  int get hashCode => color.hashCode;

  @override
  Size getHandleSize(double textLineHeight) => const Size.square(_size);

  @override
  Offset getHandleAnchor(TextSelectionHandleType type, double textLineHeight) =>
      switch (type) {
        TextSelectionHandleType.collapsed => const Offset(_size / 2, -4),
        TextSelectionHandleType.left => const Offset(_size, 0),
        TextSelectionHandleType.right => Offset.zero,
      };

  @override
  Widget buildHandle(
    BuildContext context,
    TextSelectionHandleType type,
    double textLineHeight, [
    VoidCallback? onTap,
  ]) {
    final drop = SizedBox.square(
      dimension: _size,
      child: CustomPaint(
        painter: _DropPainter(color),
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.translucent,
        ),
      ),
    );
    // The pointed corner always touches the text.
    return switch (type) {
      TextSelectionHandleType.left => Transform.rotate(
        angle: math.pi / 2,
        child: drop,
      ),
      TextSelectionHandleType.right => drop,
      TextSelectionHandleType.collapsed => Transform.rotate(
        angle: math.pi / 4,
        child: drop,
      ),
    };
  }
}

class _DropPainter extends CustomPainter {
  const _DropPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final round = Radius.circular(size.width / 2);
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Offset.zero & size,
        topRight: round,
        bottomLeft: round,
        bottomRight: round,
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_DropPainter old) => color != old.color;
}

/// Cut, copy and paste. iOS shows its own menu where it can, because that one
/// pastes without asking for permission.
Widget buildTextMenu(BuildContext context, EditableTextState field) {
  if (defaultTargetPlatform == TargetPlatform.iOS &&
      SystemContextMenu.isSupportedByField(field)) {
    return SystemContextMenu.editableText(editableTextState: field);
  }
  final items = field.contextMenuButtonItems;
  if (items.isEmpty) return const SizedBox.shrink();
  final anchors = field.contextMenuAnchors;
  final theme = Luwes.of(context);
  final top = MediaQuery.paddingOf(context).top + LSpace.s2;
  const gap = LSpace.s3;
  final above = anchors.primaryAnchor - Offset(0, top + gap);
  final below =
      (anchors.secondaryAnchor ?? anchors.primaryAnchor) -
      Offset(LSpace.s2, top - gap - 20);
  return Padding(
    padding: EdgeInsets.fromLTRB(LSpace.s2, top, LSpace.s2, LSpace.s2),
    child: CustomSingleChildLayout(
      delegate: TextSelectionToolbarLayoutDelegate(
        anchorAbove: above - const Offset(LSpace.s2, 0),
        anchorBelow: below,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(LRadius.regular),
        child: ColoredBox(
          color: theme.colors.action,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final item in items)
                  LPressable(
                    onPressed: item.onPressed,
                    haptic: LHaptic.none,
                    corners: BorderRadius.circular(LRadius.regular),
                    ringInside: true,
                    builder: (context, state) => ColoredBox(
                      color: theme.colors.onAction.withValues(
                        alpha: 0.16 * state.press,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: LSpace.s4,
                        ),
                        child: Center(
                          widthFactor: 1,
                          heightFactor: 1,
                          child: Text(
                            _nameOf(context, item),
                            style: theme.type.label.copyWith(
                              color: theme.colors.onAction,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

String _nameOf(BuildContext context, ContextMenuButtonItem item) {
  final words = WidgetsLocalizations.of(context);
  return item.label ??
      switch (item.type) {
        ContextMenuButtonType.cut => words.cutButtonLabel,
        ContextMenuButtonType.copy => words.copyButtonLabel,
        ContextMenuButtonType.paste => words.pasteButtonLabel,
        ContextMenuButtonType.selectAll => words.selectAllButtonLabel,
        ContextMenuButtonType.lookUp => words.lookUpButtonLabel,
        ContextMenuButtonType.searchWeb => words.searchWebButtonLabel,
        ContextMenuButtonType.share => words.shareButtonLabel,
        _ => item.type.name,
      };
}

/// Shows the text under the finger, enlarged above it.
final TextMagnifierConfiguration fieldMagnifier = TextMagnifierConfiguration(
  magnifierBuilder: (context, controller, info) =>
      switch (defaultTargetPlatform) {
        TargetPlatform.android || TargetPlatform.iOS => _Magnifier(info),
        _ => null,
      },
);

class _Magnifier extends StatelessWidget {
  const _Magnifier(this.info);

  final ValueNotifier<MagnifierInfo> info;

  static const Size _size = Size(120, 52);

  @override
  Widget build(BuildContext context) {
    final colors = Luwes.of(context).colors;
    return ValueListenableBuilder(
      valueListenable: info,
      builder: (context, value, _) {
        final line = value.currentLineBoundaries;
        final screen = MediaQuery.sizeOf(context);
        final x = value.globalGesturePosition.dx.clamp(
          line.left,
          math.max(line.left, line.right),
        );
        final left = (x - _size.width / 2).clamp(
          LSpace.s2,
          math.max(LSpace.s2, screen.width - _size.width - LSpace.s2),
        );
        final top = math.max(
          MediaQuery.paddingOf(context).top,
          line.center.dy - _size.height - 40,
        );
        return Positioned(
          left: left.toDouble(),
          top: top,
          child: IgnorePointer(
            child: RawMagnifier(
              size: _size,
              magnificationScale: 1.3,
              focalPointOffset: Offset(
                x - (left + _size.width / 2),
                line.center.dy - (top + _size.height / 2),
              ),
              decoration: MagnifierDecoration(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(LRadius.regular),
                  side: BorderSide(color: colors.lineStrong, width: 2),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
