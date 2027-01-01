import 'package:flutter/widgets.dart';

import 'colors.dart';
import 'icons.dart';
import 'list.dart';
import 'pressable.dart';
import 'scope.dart';
import 'stripes.dart';
import 'tokens.dart';

/// A label with an optional hint, and a mark that shows the state. The whole
/// row is the target, not only the mark.
class _MarkRow extends StatelessWidget {
  const _MarkRow({
    required this.label,
    this.hint,
    required this.mark,
    this.markFirst = false,
    this.toggled,
    this.checked,
    this.exclusive,
    required this.onPressed,
  });

  final String label;
  final String? hint;
  final Widget mark;
  final bool markFirst;
  final bool? toggled, checked, exclusive;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    final colors = theme.colors;
    final walking = Luwes.densityOf(context) == LDensity.walking;
    return LPressable(
      onPressed: onPressed,
      button: false,
      toggled: toggled,
      checked: checked,
      exclusive: exclusive,
      haptic: LHaptic.selection,
      minHeight: walking ? LTarget.walking : LTarget.edge,
      corners: BorderRadius.circular(LRadius.small),
      ringInside: true,
      builder: (context, state) => ColoredBox(
        color: colors.surfaceSunken.withValues(
          alpha: state.hovered ? 1 : state.press,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: LSpace.s4,
            vertical: 10,
          ),
          child: Row(
            spacing: LSpace.s3,
            children: [
              if (markFirst) mark,
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: theme.type.body.copyWith(
                        color: state.enabled ? colors.ink : colors.inkMuted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (hint != null)
                      Text(
                        hint!,
                        style: theme.type.caption.copyWith(
                          color: colors.inkMuted,
                        ),
                      ),
                  ],
                ),
              ),
              if (!markFirst) mark,
            ],
          ),
        ),
      ),
    );
  }
}

Duration _move(BuildContext context) =>
    lessMotion(context) ? Duration.zero : LTiming.release;

/// Turns one thing on or off, at once.
///
/// For something that is only sent with a form, use an [LCheck].
class LSwitch extends StatelessWidget {
  /// Creates a switch. A null [onChanged] disables it.
  const LSwitch({
    super.key,
    required this.label,
    this.hint,
    required this.value,
    required this.onChanged,
  });

  /// What is on or off.
  final String label;

  /// What it does.
  final String? hint;

  /// Whether it is on.
  final bool value;

  /// Called with the new value.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Luwes.of(context).colors;
    final enabled = onChanged != null;
    final knob = !enabled
        ? colors.inkMuted
        : value
        ? colors.onActive
        : colors.lineStrong;
    return _MarkRow(
      label: label,
      hint: hint,
      toggled: value,
      onPressed: enabled ? () => onChanged!(!value) : null,
      mark: AnimatedContainer(
        duration: _move(context),
        width: 62,
        height: 36,
        padding: const EdgeInsets.all(5),
        alignment: value
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        decoration: BoxDecoration(
          color: value && enabled ? colors.active : colors.surfaceSunken,
          borderRadius: BorderRadius.circular(18),
          border: value && enabled
              ? null
              : Border.all(width: 2, color: colors.lineStrong),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(color: knob, shape: BoxShape.circle),
          child: SizedBox.square(
            dimension: value && enabled ? 26 : 22,
            // The tick says "on" without relying on color.
            child: value
                ? Center(
                    child: IconTheme.merge(
                      data: IconThemeData(
                        size: 18,
                        color: enabled ? colors.active : colors.surfaceSunken,
                      ),
                      child: LIcons.check,
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

/// Agrees to something, or picks any number from a list.
class LCheck extends StatelessWidget {
  /// Creates a checkbox. A null [onChanged] disables it.
  const LCheck({
    super.key,
    required this.label,
    this.hint,
    required this.value,
    required this.onChanged,
  });

  /// What is agreed to or picked.
  final String label;

  /// More about it.
  final String? hint;

  /// Whether it is ticked.
  final bool value;

  /// Called with the new value.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Luwes.of(context).colors;
    final enabled = onChanged != null;
    return _MarkRow(
      label: label,
      hint: hint,
      checked: value,
      markFirst: true,
      onPressed: enabled ? () => onChanged!(!value) : null,
      mark: AnimatedContainer(
        duration: _move(context),
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: !value
              ? colors.surfaceRaised
              : enabled
              ? colors.action
              : colors.inkMuted,
          borderRadius: BorderRadius.circular(8),
          border: value ? null : Border.all(width: 2, color: colors.lineStrong),
        ),
        child: value
            ? Center(
                child: IconTheme.merge(
                  data: IconThemeData(
                    size: 20,
                    color: enabled ? colors.onAction : colors.surfaceRaised,
                  ),
                  child: LIcons.check,
                ),
              )
            : null,
      ),
    );
  }
}

/// One of the options in an [LChoice] or [LSegments].
@immutable
class LOption<T> {
  /// Creates an option.
  const LOption(this.value, this.label, {this.hint});

  /// What choosing it means in code.
  final T value;

  /// What people read.
  final String label;

  /// More about it. Only [LChoice] shows this.
  final String? hint;
}

/// Picks one from a list where every option deserves its own line.
///
/// For two to four short options, use [LSegments].
class LChoice<T> extends StatelessWidget {
  /// Creates a list of options.
  const LChoice({
    super.key,
    this.title,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  /// The question, above the options.
  final String? title;

  /// What can be chosen.
  final List<LOption<T>> options;

  /// The current choice, or null while there is none.
  final T? value;

  /// Called with the chosen value.
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Luwes.of(context).colors;
    return LGroup(
      title: title,
      children: [
        for (final option in options)
          _MarkRow(
            label: option.label,
            hint: option.hint,
            checked: option.value == value,
            exclusive: true,
            markFirst: true,
            onPressed: onChanged == null
                ? null
                : () => onChanged!(option.value),
            mark: AnimatedContainer(
              duration: _move(context),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.surfaceRaised,
                border: Border.all(
                  width: option.value == value ? 9 : 2,
                  color: option.value != value
                      ? colors.lineStrong
                      : onChanged == null
                      ? colors.inkMuted
                      : colors.action,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Picks one of two to four short options that sit side by side.
class LSegments<T> extends StatelessWidget {
  /// Creates a segmented control.
  const LSegments({
    super.key,
    this.label,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  /// Names the choice, above it.
  final String? label;

  /// What can be chosen.
  final List<LOption<T>> options;

  /// The current choice.
  final T value;

  /// Called with the chosen value.
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    assert(options.length >= 2 && options.length <= 4, 'Use 2 to 4 options.');
    final theme = Luwes.of(context);
    final colors = theme.colors;
    final corners = BorderRadius.circular(LRadius.regular);
    final control = Semantics(
      container: true,
      label: label,
      explicitChildNodes: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceSunken,
          borderRadius: BorderRadius.circular(LRadius.regular + LSpace.s1),
        ),
        child: Padding(
          padding: const EdgeInsets.all(LSpace.s1),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: LSpace.s1,
              children: [
                for (final option in options)
                  Expanded(
                    child: LPressable(
                      onPressed: onChanged == null
                          ? null
                          : () => onChanged!(option.value),
                      selected: option.value == value,
                      exclusive: true,
                      haptic: LHaptic.selection,
                      corners: corners,
                      ringInside: true,
                      builder: (context, state) {
                        final on = option.value == value;
                        return AnimatedContainer(
                          duration: _move(context),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(
                            horizontal: LSpace.s2,
                            vertical: LSpace.s2,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: corners,
                            color: on
                                ? colors.active
                                : colors.surfaceRaised.withValues(
                                    alpha: state.hovered ? 1 : state.press,
                                  ),
                          ),
                          child: Text(
                            option.label,
                            textAlign: TextAlign.center,
                            style: theme.type.label.copyWith(
                              color: on
                                  ? colors.onActive
                                  : state.enabled
                                  ? colors.ink
                                  : colors.inkMuted,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    if (label == null) return control;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        ExcludeSemantics(
          child: Text(
            label!,
            style: theme.type.label.copyWith(color: colors.ink),
          ),
        ),
        control,
      ],
    );
  }
}

/// Narrows a list, on or off, in a row with others.
///
/// It looks 44 logical pixels tall but can be pressed over the full 58.
class LChip extends StatelessWidget {
  /// Creates a chip. A null [onChanged] disables it.
  const LChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onChanged,
  });

  /// One or two words.
  final String label;

  /// Whether it is on.
  final bool selected;

  /// Called with the new value.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    final colors = theme.colors;
    final on = onChanged == null
        ? colors.inkMuted
        : selected
        ? colors.onActive
        : colors.ink;
    // An edge that vanishes into the background makes the chip look smaller.
    final seen =
        LContrast.ratio(colors.onActive, colors.surface) >= LContrast.shape;
    final edge = seen ? colors.onActive : colors.active;
    return LPressable(
      onPressed: onChanged == null ? null : () => onChanged!(!selected),
      selected: selected,
      haptic: LHaptic.selection,
      corners: BorderRadius.circular(LRadius.regular),
      builder: (context, state) => Center(
        widthFactor: 1,
        heightFactor: 1,
        child: AnimatedContainer(
          duration: state.press > 0 ? Duration.zero : _move(context),
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: selected
                ? colors.active
                : state.press > 0 || state.hovered
                ? colors.surfaceSunken
                : colors.surfaceRaised,
            borderRadius: BorderRadius.circular(LRadius.regular),
            border: Border.all(
              width: 2,
              color: selected ? edge : colors.lineStrong,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: LSpace.s1,
            children: [
              if (selected)
                IconTheme.merge(
                  data: IconThemeData(size: 18, color: on),
                  child: LIcons.check,
                ),
              Flexible(
                child: Text(label, style: theme.type.label.copyWith(color: on)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
