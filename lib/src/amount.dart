import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'icons.dart';
import 'pressable.dart';
import 'scope.dart';
import 'tokens.dart';

String _plain(num value) =>
    value == value.roundToDouble() ? '${value.round()}' : '$value';

/// Raises or lowers a small number.
///
/// Both buttons sit together on the side of the holding hand. Holding one
/// repeats it, faster the longer it is held.
class LStepper extends StatefulWidget {
  /// Creates a stepper. A null [onChanged] disables it.
  const LStepper({
    super.key,
    required this.label,
    this.hint,
    required this.value,
    this.min = 0,
    this.max = 99,
    this.step = 1,
    this.format,
    required this.onChanged,
  }) : assert(min <= max),
       assert(step > 0);

  /// What is counted.
  final String label;

  /// More about it.
  final String? hint;

  /// The current number.
  final int value;

  /// The lowest number.
  final int min;

  /// The highest number.
  final int max;

  /// How much one press changes.
  final int step;

  /// Writes the number, such as "3 hours".
  final String Function(int value)? format;

  /// Called with the new number.
  final ValueChanged<int>? onChanged;

  @override
  State<LStepper> createState() => _LStepperState();
}

class _LStepperState extends State<LStepper> {
  Timer? _repeat;

  int _after(int direction) =>
      (widget.value + direction * widget.step).clamp(widget.min, widget.max);

  void _change(int direction) {
    final next = _after(direction);
    if (next != widget.value) widget.onChanged?.call(next);
  }

  void _hold(int direction, [int turn = 0]) {
    if (!mounted || widget.onChanged == null) return;
    if (_after(direction) == widget.value) return;
    if (Luwes.of(context).haptics) LHaptic.selection.play();
    _change(direction);
    _repeat = Timer(
      Duration(milliseconds: math.max(50, 220 - turn * 20)),
      () => _hold(direction, turn + 1),
    );
  }

  void _letGo() => _repeat?.cancel();

  @override
  void dispose() {
    _letGo();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    final colors = theme.colors;
    final strings = Luwes.stringsOf(context);
    final right = Luwes.handOf(context) == LHand.right;
    final written = widget.format?.call(widget.value) ?? '${widget.value}';

    Widget button(int direction, String word, Widget icon) {
      final usable =
          widget.onChanged != null && _after(direction) != widget.value;
      return GestureDetector(
        excludeFromSemantics: true,
        onLongPressStart: usable ? (_) => _hold(direction) : null,
        onLongPressEnd: (_) => _letGo(),
        onLongPressCancel: _letGo,
        child: LPressable(
          onPressed: usable ? () => _change(direction) : null,
          label: '$word ${widget.label}',
          corners: BorderRadius.circular(LRadius.regular),
          builder: (context, state) => DecoratedBox(
            decoration: BoxDecoration(
              color: Color.lerp(
                colors.surfaceRaised,
                colors.surfaceSunken,
                state.hovered ? 1 : state.press,
              ),
              borderRadius: BorderRadius.circular(LRadius.regular),
              border: Border.all(
                width: 2,
                color: usable ? colors.lineStrong : colors.line,
              ),
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: IconTheme.merge(
                data: IconThemeData(
                  color: usable ? colors.ink : colors.inkMuted,
                  size: 24,
                ),
                child: icon,
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: LSpace.s4, vertical: 10),
      child: Row(
        textDirection: right ? TextDirection.ltr : TextDirection.rtl,
        spacing: LSpace.s2,
        children: [
          Expanded(
            child: MergeSemantics(
              child: Semantics(
                liveRegion: true,
                child: Column(
                  crossAxisAlignment: right
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.end,
                  children: [
                    Text(
                      widget.label,
                      style: theme.type.body.copyWith(
                        color: colors.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      written,
                      style: theme.type.heading.copyWith(
                        color: colors.ink,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    if (widget.hint != null)
                      Text(
                        widget.hint!,
                        style: theme.type.caption.copyWith(
                          color: colors.inkMuted,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          button(-1, strings.decrease, LIcons.minus),
          button(1, strings.increase, LIcons.plus),
        ],
      ),
    );
  }
}

/// Picks a rough value from a range by sliding.
///
/// For an exact number, use an [LStepper] or an LField.
class LSlider extends StatefulWidget {
  /// Creates a slider. A null [onChanged] disables it.
  const LSlider({
    super.key,
    required this.label,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.steps,
    this.format,
    required this.onChanged,
  }) : assert(min < max),
       assert(steps == null || steps > 0);

  /// What is set.
  final String label;

  /// The current value.
  final double value;

  /// The value at the start.
  final double min;

  /// The value at the end.
  final double max;

  /// How many equal steps there are. Null slides freely.
  final int? steps;

  /// Writes the value, such as "40%".
  final String Function(double value)? format;

  /// Called with the new value.
  final ValueChanged<double>? onChanged;

  @override
  State<LSlider> createState() => _LSliderState();
}

class _LSliderState extends State<LSlider> {
  static const double _knob = 34, _track = 14;
  bool _held = false, _focused = false;

  double get _range => widget.max - widget.min;
  double get _part =>
      ((widget.value - widget.min) / _range).clamp(0, 1).toDouble();

  double _snap(double part) {
    final steps = widget.steps;
    final p = part.clamp(0.0, 1.0);
    return widget.min +
        _range * (steps == null ? p : (p * steps).round() / steps);
  }

  void _set(double value) {
    if (value == widget.value) return;
    if (widget.steps != null && Luwes.of(context).haptics) {
      LHaptic.selection.play();
    }
    widget.onChanged?.call(value);
  }

  void _setAt(double x, double width) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final part = (x - _knob / 2) / math.max(1, width - _knob);
    _set(_snap(rtl ? 1 - part : part));
  }

  double _nudged(int direction) =>
      _snap(_part + direction / (widget.steps ?? 20));

  /// Up and the end of the reading direction raise the value.
  Map<ShortcutActivator, Intent> get _keys {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return {
      const SingleActivator(LogicalKeyboardKey.arrowUp): const _Nudge(1),
      const SingleActivator(LogicalKeyboardKey.arrowDown): const _Nudge(-1),
      const SingleActivator(LogicalKeyboardKey.arrowRight): _Nudge(
        rtl ? -1 : 1,
      ),
      const SingleActivator(LogicalKeyboardKey.arrowLeft): _Nudge(rtl ? 1 : -1),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    final colors = theme.colors;
    final enabled = widget.onChanged != null;
    String write(double value) => widget.format?.call(value) ?? _plain(value);
    final fill = enabled ? colors.action : colors.inkMuted;

    return Semantics(
      container: true,
      slider: true,
      enabled: enabled,
      label: widget.label,
      value: write(widget.value),
      increasedValue: write(_nudged(1)),
      decreasedValue: write(_nudged(-1)),
      onIncrease: enabled ? () => _set(_nudged(1)) : null,
      onDecrease: enabled ? () => _set(_nudged(-1)) : null,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        shortcuts: _keys,
        actions: {
          _Nudge: CallbackAction<_Nudge>(
            onInvoke: (nudge) => _set(_nudged(nudge.direction)),
          ),
        },
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExcludeSemantics(
              child: Row(
                spacing: LSpace.s3,
                children: [
                  Expanded(
                    child: Text(
                      widget.label,
                      style: theme.type.label.copyWith(color: colors.ink),
                    ),
                  ),
                  Text(
                    write(widget.value),
                    style: theme.type.label.copyWith(
                      color: colors.ink,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                void hold(bool held) => setState(() => _held = held);
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTapUp: enabled
                      ? (d) => _setAt(d.localPosition.dx, width)
                      : null,
                  onHorizontalDragStart: enabled
                      ? (d) {
                          hold(true);
                          _setAt(d.localPosition.dx, width);
                        }
                      : null,
                  onHorizontalDragUpdate: enabled
                      ? (d) => _setAt(d.localPosition.dx, width)
                      : null,
                  onHorizontalDragEnd: (_) => hold(false),
                  onHorizontalDragCancel: () => hold(false),
                  child: SizedBox(
                    height: Luwes.targetOf(context),
                    child: Stack(
                      alignment: AlignmentDirectional.centerStart,
                      children: [
                        SizedBox(
                          height: _track,
                          width: width,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: colors.surfaceSunken,
                              borderRadius: BorderRadius.circular(_track / 2),
                              border: Border.all(
                                width: 2,
                                color: colors.lineStrong,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: _track,
                          width: _knob / 2 + (width - _knob) * _part,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: fill,
                              borderRadius: BorderRadius.circular(_track / 2),
                            ),
                          ),
                        ),
                        PositionedDirectional(
                          start: (width - _knob) * _part,
                          child: LFocusRing(
                            visible: _focused,
                            corners: BorderRadius.circular(_knob / 2),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _held ? colors.active : fill,
                                border: Border.all(
                                  width: 4,
                                  color: _held ? fill : colors.surfaceRaised,
                                ),
                              ),
                              child: const SizedBox.square(dimension: _knob),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Nudge extends Intent {
  const _Nudge(this.direction);

  final int direction;
}
