import 'package:flutter/widgets.dart';
import 'package:luwes/luwes.dart';

/// A whole phone screen, drawn small.
class SmallScreen extends StatelessWidget {
  const SmallScreen({super.key, this.opened = false, required this.child});

  /// Whether it opened from another screen, so that there is a way back.
  final bool opened;

  final Widget child;

  static const Size _size = Size(390, 720);

  @override
  Widget build(BuildContext context) {
    final colors = Luwes.of(context).colors;
    return SizedBox(
      height: 320,
      child: FittedBox(
        child: DecoratedBox(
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
                // Its own navigator, so that it has its own way back.
                child: Navigator(
                  onDidRemovePage: (_) {},
                  pages: [
                    if (opened) const LPage(child: SizedBox()),
                    LPage(child: PopScope(canPop: false, child: child)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
