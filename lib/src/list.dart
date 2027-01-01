import 'package:flutter/widgets.dart';

import 'beside.dart';
import 'icons.dart';
import 'pressable.dart';
import 'scope.dart';
import 'tokens.dart';

/// Rows that belong together, on one card.
class LGroup extends StatelessWidget {
  /// Creates a group.
  const LGroup({super.key, this.title, this.note, required this.children});

  /// Names the group, above the card.
  final String? title;

  /// Explains the group, below the card.
  final String? note;

  /// Usually [LRow]s. A line is drawn between them.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    final colors = theme.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: LSpace.s2,
      children: [
        if (title != null)
          Semantics(
            header: true,
            child: Text(
              title!,
              style: theme.type.heading.copyWith(color: colors.ink),
            ),
          ),
        ClipRRect(
          borderRadius: Luwes.cornersOf(context),
          child: ColoredBox(
            color: colors.surfaceRaised,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, child) in children.indexed) ...[
                  if (i > 0)
                    SizedBox(height: 1, child: ColoredBox(color: colors.line)),
                  child,
                ],
              ],
            ),
          ),
        ),
        if (note != null)
          Text(
            note!,
            style: theme.type.caption.copyWith(color: colors.inkMuted),
          ),
      ],
    );
  }
}

/// One line of a list: a title, what supports it, and a value.
///
/// It is at least 64 logical pixels (10.2 mm) tall. [trailing] is its own
/// touch target, so a delete button there is never pressed by the row.
class LRow extends StatelessWidget {
  /// Creates a row. Without [onPressed] it is only for reading.
  const LRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.value,
    this.trailing,
    this.onPressed,
    this.chevron = false,
  });

  /// What the row is about.
  final String title;

  /// More about it, on a second line.
  final String? subtitle;

  /// Before the title, such as an icon or an [LAvatar].
  final Widget? leading;

  /// At the end of the row, such as an amount.
  final String? value;

  /// After the row, such as an [LIconButton].
  final Widget? trailing;

  /// Called on a press.
  final VoidCallback? onPressed;

  /// Shows an arrow, for rows that open another screen.
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    final colors = theme.colors;
    final walking = Luwes.densityOf(context) == LDensity.walking;
    final height = walking ? LTarget.walking : LTarget.edge;
    final strong = theme.type.body.copyWith(
      color: colors.ink,
      fontWeight: FontWeight.w700,
    );
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: strong),
        if (subtitle != null)
          Text(
            subtitle!,
            style: theme.type.caption.copyWith(color: colors.inkMuted),
          ),
      ],
    );
    final content = Padding(
      padding: EdgeInsets.fromLTRB(
        LSpace.s4,
        10,
        trailing == null ? LSpace.s4 : LSpace.s2,
        10,
      ),
      child: Row(
        spacing: LSpace.s3,
        children: [
          if (leading != null)
            IconTheme.merge(
              data: IconThemeData(color: colors.ink, size: 24),
              child: leading!,
            ),
          Expanded(
            child: value == null
                ? words
                : Beside(
                    gap: LSpace.s3,
                    after: Text(
                      value!,
                      textAlign: TextAlign.end,
                      style: strong.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    child: words,
                  ),
          ),
          if (chevron)
            IconTheme.merge(
              data: IconThemeData(color: colors.inkMuted, size: 20),
              child: LIcons.chevronRight,
            ),
        ],
      ),
    );
    final Widget main = onPressed == null
        ? MergeSemantics(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: height),
              child: content,
            ),
          )
        : LPressable(
            onPressed: onPressed,
            minHeight: height,
            corners: BorderRadius.circular(LRadius.small),
            ringInside: true,
            builder: (context, state) => ColoredBox(
              color: colors.surfaceSunken.withValues(
                alpha: state.hovered ? 1 : state.press,
              ),
              child: content,
            ),
          );
    if (trailing == null) return main;
    return Row(
      children: [
        Expanded(child: main),
        trailing!,
        const SizedBox(width: LSpace.s1),
      ],
    );
  }
}

/// A person or company as a picture, or as initials until there is one.
class LAvatar extends StatelessWidget {
  /// Creates an avatar.
  const LAvatar(this.name, {super.key, this.image, this.size = 44});

  /// Whose picture it is.
  final String name;

  /// The picture.
  final ImageProvider? image;

  /// Width and height.
  final double size;

  /// The first letters of the first and last word.
  static String initialsOf(String name) {
    final words = name.trim().split(RegExp(r'\s+'))
      ..removeWhere((word) => word.isEmpty);
    if (words.isEmpty) return '';
    final first = words.first.characters.first;
    final last = words.length > 1 ? words.last.characters.first : '';
    return '$first$last'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    final initials = Center(
      child: Text(
        initialsOf(name),
        textScaler: TextScaler.noScaling,
        style: theme.type.label.copyWith(
          color: theme.colors.ink,
          fontSize: size * 0.36,
          height: 1,
        ),
      ),
    );
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.32),
        child: SizedBox.square(
          dimension: size,
          child: ColoredBox(
            color: theme.colors.surfaceSunken,
            child: image == null
                ? initials
                : Image(
                    image: image!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => initials,
                  ),
          ),
        ),
      ),
    );
  }
}
