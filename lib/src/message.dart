import 'package:flutter/widgets.dart';

import 'colors.dart';
import 'icons.dart';
import 'scope.dart';
import 'tokens.dart';

/// What a message or badge means. Each tone has its own icon, so color never
/// explains anything alone.
enum LTone {
  /// Neither good nor bad.
  neutral,

  /// It worked.
  success,

  /// It needs care.
  warning,

  /// It failed or will be lost.
  danger;

  /// Text and icon color.
  Color on(LColors colors) => switch (this) {
    neutral => colors.ink,
    success => colors.success,
    warning => colors.warning,
    danger => colors.danger,
  };

  /// Background color.
  Color ground(LColors colors) => switch (this) {
    neutral => colors.surfaceSunken,
    success => colors.successSoft,
    warning => colors.warningSoft,
    danger => colors.dangerSoft,
  };

  /// The icon that goes with it.
  Widget get icon => switch (this) {
    neutral => LIcons.info,
    success => LIcons.check,
    warning || danger => LIcons.alert,
  };
}

/// A short state in one or two words, such as "Paid" or "Due tomorrow".
class LBadge extends StatelessWidget {
  /// Creates a badge.
  const LBadge(this.label, {super.key, this.tone = LTone.neutral});

  /// One or two words.
  final String label;

  /// What it means.
  final LTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    final on = tone.on(theme.colors);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tone.ground(theme.colors),
        borderRadius: BorderRadius.circular(LRadius.small),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: LSpace.s1,
          children: [
            if (tone != LTone.neutral)
              IconTheme.merge(
                data: IconThemeData(color: on, size: 16),
                child: tone.icon,
              ),
            Flexible(
              child: Text(label, style: theme.type.tab.copyWith(color: on)),
            ),
          ],
        ),
      ),
    );
  }
}

/// A message that stays on the screen, with an optional way to act on it.
///
/// Say what happened and what to do: "No connection. Changes are saved on this
/// phone." For something that can be undone, use LUndo.
class LNotice extends StatelessWidget {
  /// Creates a notice.
  const LNotice({
    super.key,
    required this.message,
    this.title,
    this.tone = LTone.neutral,
    this.action,
  });

  /// What happened and what to do about it.
  final String message;

  /// The point in a few words.
  final String? title;

  /// What it means.
  final LTone tone;

  /// Often an [LButton.quiet].
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    final colors = theme.colors;
    return Semantics(
      container: true,
      liveRegion: tone != LTone.neutral,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tone.ground(colors),
          borderRadius: Luwes.cornersOf(context),
        ),
        child: Padding(
          padding: const EdgeInsets.all(LSpace.s4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: LSpace.s3,
            children: [
              IconTheme.merge(
                data: IconThemeData(color: tone.on(colors), size: 24),
                child: tone.icon,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: LSpace.s1,
                  children: [
                    if (title != null)
                      Text(
                        title!,
                        style: theme.type.label.copyWith(color: colors.ink),
                      ),
                    Text(
                      message,
                      style: theme.type.body.copyWith(color: colors.ink),
                    ),
                    if (action != null)
                      Padding(
                        padding: const EdgeInsets.only(top: LSpace.s2),
                        child: action,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What a screen shows when there is nothing to list yet.
class LEmpty extends StatelessWidget {
  /// Creates an empty state.
  const LEmpty({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  /// Often one of [LIcons].
  final Widget icon;

  /// What is missing, such as "No invoices yet".
  final String title;

  /// What will appear here and how to begin.
  final String message;

  /// The way to begin, if it is not in the dock already.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    final colors = theme.colors;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(LSpace.s5),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: LSpace.s2,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surfaceSunken,
                  borderRadius: Luwes.cornersOf(context),
                ),
                child: SizedBox.square(
                  dimension: 88,
                  child: Center(
                    child: IconTheme.merge(
                      data: IconThemeData(color: colors.ink, size: 40),
                      child: icon,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: LSpace.s1),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.type.heading.copyWith(color: colors.ink),
              ),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.type.body.copyWith(color: colors.inkMuted),
              ),
              if (action != null)
                Padding(
                  padding: const EdgeInsets.only(top: LSpace.s3),
                  child: action,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
