import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'button.dart';
import 'icons.dart';
import 'pressable.dart';
import 'scope.dart';
import 'stripes.dart';
import 'tokens.dart';

/// One choice in an [LFan].
@immutable
class LFanItem {
  /// Creates a choice.
  const LFanItem(this.label, this.icon, {required this.onPressed});

  /// One word under the icon.
  final String label;

  /// Often one of [LIcons].
  final Widget icon;

  /// Called after the fan has closed.
  final VoidCallback onPressed;
}

/// A button that opens two to four choices around the thumb, each at the same
/// distance.
///
/// On computers, circular menus were searched faster and with fewer errors
/// than lists (Callahan et al. 1988, https://doi.org/10.1145/57167.57182). It
/// has not been tested on phones, so try it with your users first.
///
/// For more than four choices, use showLActions.
class LFan extends StatefulWidget {
  /// Creates a fan.
  const LFan({
    super.key,
    required this.label,
    this.icon = LIcons.plus,
    required this.items,
  });

  /// What the button does, such as "New".
  final String label;

  /// Shown before the label.
  final Widget icon;

  /// The choices, most used first.
  final List<LFanItem> items;

  /// Width and height of a choice.
  static const double _size = 76;

  /// Angle of each choice in degrees above the horizon, and the distance that
  /// keeps at least 8 logical pixels between them.
  static (List<double>, double) _spread(int count) => switch (count) {
    2 => (const [20, 80], 120),
    3 => (const [0, 45, 90], 140),
    _ => (const [0, 27, 63, 90], 196),
  };

  @override
  State<LFan> createState() => _LFanState();
}

class _LFanState extends State<LFan> with SingleTickerProviderStateMixin {
  final OverlayPortalController _portal = OverlayPortalController();
  final FocusNode _button = FocusNode();
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: LTiming.enter,
  );
  bool _open = false;

  void _show() {
    setState(() => _open = true);
    _portal.show();
    if (lessMotion(context)) {
      _motion.value = 1;
    } else {
      _motion.forward(from: 0);
    }
  }

  void _hide() {
    if (!_open) return;
    setState(() => _open = false);
    _portal.hide();
    _button.requestFocus();
  }

  void _choose(LFanItem item) {
    _hide();
    item.onPressed();
  }

  @override
  void dispose() {
    _motion.dispose();
    _button.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.items.length;
    assert(count >= 2 && count <= 4, 'Use 2 to 4 choices.');
    return PopScope(
      canPop: !_open,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _hide();
      },
      child: OverlayPortal.overlayChildLayoutBuilder(
        controller: _portal,
        overlayChildBuilder: _choices,
        child: LButton(
          label: widget.label,
          icon: widget.icon,
          focusNode: _button,
          onPressed: _show,
        ),
      ),
    );
  }

  Widget _choices(BuildContext context, OverlayChildLayoutInfo info) {
    final button = MatrixUtils.transformRect(
      info.childPaintTransform,
      Offset.zero & info.childSize,
    );
    final right = Luwes.handOf(context) == LHand.right;
    final (angles, distance) = LFan._spread(widget.items.length);
    const half = LFan._size / 2;
    // The thumb rests at the end of the button on the side of the hand.
    final from = Offset(
      right ? button.right - half : button.left + half,
      button.top - LSpace.s2 - half,
    );

    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): _hide},
      child: FocusScope(
        autofocus: true,
        child: Semantics(
          scopesRoute: true,
          explicitChildNodes: true,
          label: widget.label,
          child: Stack(
            children: [
              FadeTransition(
                opacity: _motion,
                child: ModalBarrier(
                  color: const Color(0x7A000000),
                  onDismiss: _hide,
                  semanticsLabel: Luwes.stringsOf(context).close,
                ),
              ),
              Positioned.fromRect(
                rect: button,
                child: LButton(
                  label: Luwes.stringsOf(context).close,
                  icon: LIcons.close,
                  onPressed: _hide,
                ),
              ),
              for (final (i, item) in widget.items.indexed)
                AnimatedBuilder(
                  animation: _motion,
                  builder: (context, child) {
                    final t = Curves.easeOutBack.transform(_motion.value);
                    final angle = angles[i] * math.pi / 180;
                    final center =
                        from +
                        Offset(
                              (right ? -1 : 1) * math.cos(angle),
                              -math.sin(angle),
                            ) *
                            distance *
                            t;
                    return Positioned(
                      left: center.dx - half,
                      top: center.dy - half,
                      child: Opacity(
                        opacity: _motion.value.clamp(0, 1),
                        child: child,
                      ),
                    );
                  },
                  child: _Choice(item: item, onPressed: () => _choose(item)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({required this.item, required this.onPressed});

  final LFanItem item;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    final colors = theme.colors;
    final corners = Luwes.cornersOf(context);
    return SizedBox.square(
      dimension: LFan._size,
      child: LPressable(
        onPressed: onPressed,
        corners: corners,
        builder: (context, state) => DecoratedBox(
          decoration: BoxDecoration(
            color: colors.active,
            borderRadius: corners,
            border: state.press > 0
                ? Border.all(width: 4, color: colors.onActive)
                : null,
          ),
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.2,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: LSpace.s1,
              children: [
                IconTheme.merge(
                  data: IconThemeData(color: colors.onActive, size: 24),
                  child: item.icon,
                ),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.type.tab.copyWith(color: colors.onActive),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
