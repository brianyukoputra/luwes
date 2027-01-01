import 'package:flutter/widgets.dart';
import 'package:luwes/luwes.dart';

/// A whole phone screen: drawn small here, and live at full size on a page of
/// its own. Its buttons would be too small to press in the picture.
class WholeScreen extends StatelessWidget {
  const WholeScreen({super.key, required this.name, required this.child});

  /// The component that is shown.
  final String name;

  /// The screen.
  final Widget child;

  static const Size _size = Size(390, 720);

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    final right = Luwes.handOf(context) == LHand.right;
    final walking = Luwes.densityOf(context) == LDensity.walking;
    void open() {
      Navigator.of(context).push(
        LPageRoute<void>(
          fullscreenDialog: true,
          builder: (_) => _FullSize(name: name, child: child),
        ),
      );
    }

    return Row(
      textDirection: right ? TextDirection.ltr : TextDirection.rtl,
      spacing: LSpace.s4,
      children: [
        GestureDetector(
          onTap: open,
          excludeFromSemantics: true,
          child: SizedBox(
            height: walking ? 200 : 250,
            child: FittedBox(child: _picture(context, theme.colors)),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: LSpace.s3,
            children: [
              Text(
                'Every button in it works.',
                style: theme.type.caption.copyWith(
                  color: theme.colors.inkMuted,
                ),
              ),
              LButton.quiet(label: 'Open', icon: LIcons.play, onPressed: open),
            ],
          ),
        ),
      ],
    );
  }

  Widget _picture(BuildContext context, LColors colors) => DecoratedBox(
    position: DecorationPosition.foreground,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(44),
      border: Border.all(color: colors.lineStrong, width: 5),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(44),
      child: SizedBox.fromSize(
        size: _size,
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(
            size: _size,
            padding: EdgeInsets.zero,
            viewPadding: EdgeInsets.zero,
            viewInsets: EdgeInsets.zero,
          ),
          child: IgnorePointer(
            child: ExcludeSemantics(child: ExcludeFocus(child: child)),
          ),
        ),
      ),
    ),
  );
}

/// The screen as it is in an app, with a way out below it.
class _FullSize extends StatelessWidget {
  const _FullSize({required this.name, required this.child});

  final String name;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    final media = MediaQuery.of(context);
    final right = Luwes.handOf(context) == LHand.right;
    // The keyboard needs the room more.
    final typing = media.viewInsets.bottom > 0;
    return ColoredBox(
      color: theme.colors.surfaceSunken,
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(LRadius.thumb),
              ),
              child: LayoutBuilder(
                builder: (context, room) => MediaQuery(
                  data: typing
                      ? media
                      : media
                            .removePadding(removeBottom: true)
                            .copyWith(size: room.biggest),
                  child: child,
                ),
              ),
            ),
          ),
          if (!typing)
            Padding(
              padding: EdgeInsets.fromLTRB(
                LSpace.s4,
                LSpace.s2,
                LSpace.s4,
                LSpace.s2 + media.padding.bottom,
              ),
              child: Row(
                textDirection: right ? TextDirection.ltr : TextDirection.rtl,
                spacing: LSpace.s3,
                children: [
                  Expanded(
                    child: Text(
                      '$name at full size',
                      textAlign: right ? TextAlign.left : TextAlign.right,
                      style: theme.type.caption.copyWith(
                        color: theme.colors.ink,
                      ),
                    ),
                  ),
                  LButton.quiet(
                    label: 'Close',
                    icon: LIcons.close,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
