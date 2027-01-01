import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'colors.dart';
import 'icons.dart';
import 'pressable.dart';
import 'scope.dart';
import 'stripes.dart';
import 'tokens.dart';

enum _Kind { primary, quiet, danger, active }

enum _Phase { rest, working, done }

/// A button that answers at once and shows its own progress.
///
/// It is 58 logical pixels tall (9.2 mm), or 88 (14 mm) with
/// [LDensity.walking].
///
/// When [onPressed] returns a future, the button ignores further presses until
/// it completes. Work that takes longer than a second shows [busyLabel] on a
/// striped fill, and [doneLabel] appears for a moment at the end.
///
/// ```dart
/// LButton(
///   label: 'Send invoice',
///   icon: LIcons.send,
///   busyLabel: 'Sending',
///   doneLabel: 'Sent',
///   onPressed: () => api.send(invoice),
/// )
/// ```
class LButton extends StatefulWidget {
  /// The main action. Use one per screen.
  const LButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.busyLabel,
    this.doneLabel,
    this.progress,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
  }) : _kind = _Kind.primary;

  /// A second action beside the main one.
  const LButton.quiet({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.busyLabel,
    this.doneLabel,
    this.progress,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
  }) : _kind = _Kind.quiet;

  /// Deletes something. Keep it away from the main action.
  const LButton.danger({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.busyLabel,
    this.doneLabel,
    this.progress,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
  }) : _kind = _Kind.danger;

  /// The one thing to do on a dark bar, such as undo.
  const LButton.active({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.busyLabel,
    this.doneLabel,
    this.progress,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
  }) : _kind = _Kind.active;

  /// A verb with its object, such as "Send invoice".
  final String label;

  /// Shown before the label, often one of [LIcons].
  final Widget? icon;

  /// Called on a press. Return a future to show its progress. Null disables
  /// the button.
  final FutureOr<void> Function()? onPressed;

  /// Replaces [label] once work has taken longer than a second.
  final String? busyLabel;

  /// Replaces [label] for a moment after work is done.
  final String? doneLabel;

  /// Progress of the work from 0 to 1, if it is known.
  final ValueListenable<double>? progress;

  /// Whether it fills the width it is given.
  final bool expand;

  /// Controls keyboard focus.
  final FocusNode? focusNode;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  final _Kind _kind;

  /// How long [doneLabel] stays.
  static const Duration doneFor = Duration(milliseconds: 1600);

  @override
  State<LButton> createState() => _LButtonState();
}

class _LButtonState extends State<LButton> {
  _Phase _phase = _Phase.rest;
  bool _slow = false;
  Timer? _timer;

  Future<void> _press() async {
    final work = widget.onPressed!();
    if (work is! Future<void>) return;
    setState(() => _phase = _Phase.working);
    _timer = Timer(LTiming.quiet, () => setState(() => _slow = true));
    var done = false;
    try {
      await work;
      done = widget.doneLabel != null;
    } finally {
      _timer?.cancel();
      if (mounted) {
        setState(() {
          _slow = false;
          _phase = done ? _Phase.done : _Phase.rest;
        });
        if (done) {
          _timer = Timer(
            LButton.doneFor,
            () => setState(() => _phase = _Phase.rest),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  ({Color fill, Color on, Color ring, Color? border}) _paint(LColors c) {
    if (widget.onPressed == null) {
      return (
        fill: c.surfaceSunken,
        on: c.inkMuted,
        ring: c.surfaceSunken,
        border: null,
      );
    }
    return switch (widget._kind) {
      _Kind.primary => (
        fill: c.action,
        on: c.onAction,
        ring: c.active,
        border: null,
      ),
      _Kind.quiet => (
        fill: c.surfaceRaised,
        on: c.ink,
        ring: c.ink,
        border: c.lineStrong,
      ),
      _Kind.active => (
        fill: c.active,
        on: c.onActive,
        ring: c.onActive,
        border: null,
      ),
      _Kind.danger => (
        fill: c.danger,
        on: c.onDanger,
        ring: c.onDanger,
        border: null,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    final corners = Luwes.cornersOf(context);
    final walking = Luwes.densityOf(context) == LDensity.walking;
    final paint = _paint(theme.colors);
    final still = lessMotion(context);
    final doneLabel = widget.doneLabel;
    // The app may take the word away while it shows.
    final done = _phase == _Phase.done && doneLabel != null;
    final busy = _phase == _Phase.working && _slow;

    Widget label(String text) => Text(
      text,
      textAlign: TextAlign.center,
      style: theme.type.label.copyWith(
        color: paint.on,
        fontSize: walking ? 20 : null,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );

    final progress = widget.progress;
    final Widget text;
    if (busy && progress != null) {
      text = ValueListenableBuilder(
        valueListenable: progress,
        builder: (context, value, _) =>
            label('${widget.busyLabel ?? widget.label} ${percent(value)}'),
      );
    } else {
      text = label(
        busy
            ? widget.busyLabel ?? widget.label
            : done
            ? doneLabel
            : widget.label,
      );
    }

    final icon = done ? LIcons.check : widget.icon;
    final row = Padding(
      padding: EdgeInsets.symmetric(horizontal: walking ? 36 : 26, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            IconTheme.merge(
              data: IconThemeData(color: paint.on, size: walking ? 30 : 24),
              child: icon,
            ),
            const SizedBox(width: 10),
          ],
          Flexible(child: text),
        ],
      ),
    );

    Widget fill(double? value) => StripeFill(
      value: value,
      color: Color.lerp(paint.fill, paint.on, 0.2)!,
      stripe: Color.lerp(paint.fill, paint.on, 0.32)!,
    );

    final button = LPressable(
      onPressed: widget.onPressed == null ? null : _press,
      busy: _phase == _Phase.working,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      corners: corners,
      builder: (context, state) => Transform.scale(
        scale: still ? 1 : 1 - 0.03 * state.press,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: pressedFill(theme.colors, paint.fill, paint.on, state),
            borderRadius: corners,
          ),
          child: ClipRRect(
            borderRadius: corners,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (busy)
                  Positioned.fill(
                    child: progress == null
                        ? fill(null)
                        : ValueListenableBuilder(
                            valueListenable: progress,
                            builder: (context, value, _) => fill(value),
                          ),
                  ),
                Semantics(liveRegion: busy || done, child: row),
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: corners,
                        border: state.press > 0
                            ? Border.all(
                                width: 4,
                                color: paint.ring.withValues(
                                  alpha: state.press,
                                ),
                              )
                            : paint.border == null
                            ? null
                            : Border.all(width: 2, color: paint.border!),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return widget.expand
        ? SizedBox(width: double.infinity, child: button)
        : button;
  }
}

/// A button with only an icon, for places too tight for a word.
///
/// Prefer [LButton]. An icon alone is much harder to understand the first
/// time, so [label] is required: screen readers read it.
class LIconButton extends StatelessWidget {
  /// Creates an icon button.
  const LIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.danger = false,
    this.color,
    this.focusNode,
  });

  /// What is drawn, often one of [LIcons].
  final Widget icon;

  /// A verb with its object, such as "Delete invoice".
  final String label;

  /// Called on a press. Null disables the button.
  final VoidCallback? onPressed;

  /// Whether it deletes something.
  final bool danger;

  /// Color of the icon on a background of its own.
  final Color? color;

  /// Controls keyboard focus.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final colors = Luwes.of(context).colors;
    final corners = BorderRadius.circular(LRadius.regular);
    final color =
        this.color ??
        (onPressed == null
            ? colors.inkMuted
            : danger
            ? colors.danger
            : colors.ink);
    return LPressable(
      onPressed: onPressed,
      label: label,
      focusNode: focusNode,
      corners: corners,
      builder: (context, state) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: corners,
          color: this.color != null
              ? color.withValues(alpha: 0.16 * state.press)
              : (danger ? colors.dangerSoft : colors.surfaceSunken).withValues(
                  alpha: state.hovered ? 1 : state.press,
                ),
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: IconTheme.merge(
            data: IconThemeData(color: color, size: 24),
            child: icon,
          ),
        ),
      ),
    );
  }
}
