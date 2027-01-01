import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'colors.dart';
import 'scope.dart';
import 'tokens.dart';

/// The vibration played when a press is accepted.
enum LHaptic {
  /// A light tap, for buttons.
  press,

  /// A tick, for switching between choices.
  selection,

  /// Nothing.
  none;

  /// Plays the vibration.
  void play() {
    switch (this) {
      case LHaptic.press:
        HapticFeedback.lightImpact();
      case LHaptic.selection:
        HapticFeedback.selectionClick();
      case LHaptic.none:
    }
  }
}

/// How a pressable looks right now.
@immutable
class LPressState {
  /// Creates a state.
  const LPressState({
    required this.press,
    required this.hovered,
    required this.enabled,
  });

  /// 1 while pressed, then back to 0 over [LTiming.release].
  final double press;

  /// Whether a mouse is over it.
  final bool hovered;

  /// Whether it can be pressed.
  final bool enabled;
}

/// The base of everything that can be tapped.
///
/// The pressed state shows on the next frame, also inside a scrolling list,
/// where Flutter's own tap recognizer waits up to 100 ms. Buttons start to
/// feel worse when visible feedback takes longer than that (Kaaresoja,
/// Brewster & Lantz 2014, https://doi.org/10.1145/2611387).
class LPressable extends StatefulWidget {
  /// Creates a pressable. A null [onPressed] disables it.
  const LPressable({
    super.key,
    required this.onPressed,
    required this.builder,
    this.label,
    this.value,
    this.button = true,
    this.selected,
    this.toggled,
    this.checked,
    this.expanded,
    this.exclusive,
    this.busy = false,
    this.haptic = LHaptic.press,
    this.corners,
    this.minWidth,
    this.minHeight,
    this.ringInside = false,
    this.focusNode,
    this.autofocus = false,
  });

  /// Called when the press is accepted.
  final VoidCallback? onPressed;

  /// Draws the content for a state.
  final Widget Function(BuildContext context, LPressState state) builder;

  /// Read by screen readers in place of the text inside.
  final String? label;

  /// The current value, read after the label.
  final String? value;

  /// Whether screen readers call it a button.
  final bool button;

  /// Whether it is the current choice.
  final bool? selected;

  /// Whether it is on, for switches.
  final bool? toggled;

  /// Whether it is ticked, for checkboxes and radio buttons.
  final bool? checked;

  /// Whether what it opens is open.
  final bool? expanded;

  /// Whether only one of its group can be chosen.
  final bool? exclusive;

  /// Ignores presses while keeping keyboard focus, for work in progress.
  final bool busy;

  /// The vibration played when a press is accepted.
  final LHaptic haptic;

  /// The shape of the focus ring. Defaults to [Luwes.cornersOf].
  final BorderRadius? corners;

  /// Smallest width. Defaults to [Luwes.targetOf].
  final double? minWidth;

  /// Smallest height. Defaults to [Luwes.targetOf].
  final double? minHeight;

  /// Draws the focus ring inside the edge, for content that is clipped.
  final bool ringInside;

  /// Controls keyboard focus.
  final FocusNode? focusNode;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  @override
  State<LPressable> createState() => _LPressableState();
}

class _LPressableState extends State<LPressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: LTiming.release,
  );
  Offset? _down;
  bool _hovered = false, _focused = false;

  bool get _enabled => widget.onPressed != null;

  void _handleDown(PointerDownEvent event) {
    final mouse = event.kind == PointerDeviceKind.mouse;
    if (!_enabled || widget.busy) return;
    if (mouse && event.buttons != kPrimaryButton) return;
    _down = event.position;
    _press.value = 1;
  }

  void _handleMove(PointerMoveEvent event) {
    final down = _down;
    // The finger is scrolling, so this is not a press anymore.
    if (down != null && (event.position - down).distance > kTouchSlop) {
      _release();
    }
  }

  void _release() {
    if (_down == null) return;
    _down = null;
    _press.reverse();
  }

  void _activate() {
    final onPressed = widget.onPressed;
    if (onPressed == null || widget.busy) return;
    if (Luwes.of(context).haptics) widget.haptic.play();
    onPressed();
  }

  void _activateFromKeyboard(Intent intent) {
    if (widget.busy) return;
    _press
      ..value = 1
      ..reverse();
    _activate();
  }

  @override
  void didUpdateWidget(LPressable old) {
    super.didUpdateWidget(old);
    if (!_enabled) _release();
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final target = Luwes.targetOf(context);
    Widget content = AnimatedBuilder(
      animation: _press,
      builder: (context, _) => widget.builder(
        context,
        LPressState(press: _press.value, hovered: _hovered, enabled: _enabled),
      ),
    );
    if (widget.label != null) content = ExcludeSemantics(child: content);
    return Semantics(
      container: true,
      button: widget.button,
      enabled: _enabled,
      label: widget.label,
      value: widget.value,
      selected: widget.selected,
      toggled: widget.toggled,
      checked: widget.checked,
      expanded: widget.expanded,
      inMutuallyExclusiveGroup: widget.exclusive,
      onTap: _enabled ? _activate : null,
      child: FocusableActionDetector(
        enabled: _enabled,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        mouseCursor: _enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        onShowHoverHighlight: (value) => setState(() => _hovered = value),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: _activateFromKeyboard,
          ),
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
            onInvoke: _activateFromKeyboard,
          ),
        },
        child: Listener(
          onPointerDown: _handleDown,
          onPointerMove: _handleMove,
          onPointerUp: (_) => _release(),
          onPointerCancel: (_) => _release(),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: _enabled ? _activate : null,
            child: LFocusRing(
              visible: _focused,
              inside: widget.ringInside,
              corners: widget.corners,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: widget.minWidth ?? target,
                  minHeight: widget.minHeight ?? target,
                ),
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws a 3 px ring around [child], 3 px away from it.
///
/// The ring paints outside the child, so nothing moves when it appears.
class LFocusRing extends StatelessWidget {
  /// Creates a ring that shows while [visible].
  const LFocusRing({
    super.key,
    required this.visible,
    this.inside = false,
    this.corners,
    required this.child,
  });

  /// Whether the ring shows.
  final bool visible;

  /// Whether it is drawn just inside the child instead of around it.
  final bool inside;

  /// The shape of the child. Defaults to [Luwes.cornersOf].
  final BorderRadius? corners;

  /// The control the ring goes around.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: visible
          ? _RingPainter(
              corners ?? Luwes.cornersOf(context),
              Luwes.of(context).colors.focus,
              inside ? -1.5 : 4.5,
            )
          : null,
      child: child,
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.corners, this.color, this.distance);

  final BorderRadius corners;
  final Color color;
  final double distance;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRRect(
      corners.toRRect(Offset.zero & size).inflate(distance),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      corners != old.corners || color != old.color || distance != old.distance;
}

/// The color of a filled control while it is pressed or hovered.
Color pressedFill(LColors colors, Color fill, Color on, LPressState state) {
  final amount = 0.12 * state.press + (state.hovered ? 0.06 : 0);
  return amount == 0 ? fill : Color.lerp(fill, on, amount)!;
}
