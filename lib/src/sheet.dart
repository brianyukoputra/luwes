import 'dart:async';

import 'package:flutter/widgets.dart';

import 'button.dart';
import 'icons.dart';
import 'list.dart';
import 'scope.dart';
import 'stripes.dart';
import 'tokens.dart';

/// Opens a sheet from the bottom, over the current screen.
///
/// Like an [LScreen], the title is at the top and the controls are at the
/// bottom, on the side of the holding hand. A close button is always there.
/// Swiping the title down or tapping outside closes the sheet too.
///
/// The future completes with what the sheet was popped with, or null.
Future<T?> showLSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
  WidgetBuilder? primary,
  String? closeLabel,
}) {
  return Navigator.of(context, rootNavigator: true).push<T>(
    _SheetRoute<T>(
      title: title,
      builder: builder,
      primary: primary,
      closeLabel: closeLabel,
      still: lessMotion(context),
      barrier: Luwes.stringsOf(context).close,
    ),
  );
}

class _SheetRoute<T> extends PopupRoute<T> {
  _SheetRoute({
    required this.title,
    required this.builder,
    required this.primary,
    required this.closeLabel,
    required this.still,
    required this.barrier,
  });

  final String title;
  final WidgetBuilder builder;
  final WidgetBuilder? primary;
  final String? closeLabel;
  final bool still;
  final String barrier;

  @override
  Color get barrierColor => const Color(0x7A000000);

  @override
  bool get barrierDismissible => true;

  @override
  String get barrierLabel => barrier;

  @override
  Duration get transitionDuration => still ? Duration.zero : LTiming.enter;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => _Sheet<T>(route: this);

  /// Opens and closes the sheet.
  AnimationController get motion => controller!;

  /// Whether a finger moved it, so that it moves evenly from there.
  bool follows = false;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => SlideTransition(
    position: animation.drive(
      Tween(
        begin: const Offset(0, 1),
        end: Offset.zero,
      ).chain(CurveTween(curve: follows ? Curves.linear : Curves.easeOutCubic)),
    ),
    child: child,
  );
}

class _Sheet<T> extends StatefulWidget {
  const _Sheet({required this.route});

  final _SheetRoute<T> route;

  @override
  State<_Sheet<T>> createState() => _SheetState<T>();
}

class _SheetState<T> extends State<_Sheet<T>> {
  final GlobalKey _card = GlobalKey();

  void _drag(DragUpdateDetails details) {
    final height = _card.currentContext!.size!.height;
    widget.route
      ..follows = true
      ..motion.value -= details.primaryDelta! / height;
  }

  void _drop(DragEndDetails details) {
    final route = widget.route;
    final fast = details.primaryVelocity! > 700;
    if (fast || route.motion.value < 0.6) {
      Navigator.of(context).pop();
    } else {
      route.motion.forward().whenComplete(() => route.follows = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final route = widget.route;
    final theme = Luwes.of(context);
    final colors = theme.colors;
    final media = MediaQuery.of(context);
    final right = Luwes.handOf(context) == LHand.right;
    final keyboard = media.viewInsets.bottom;
    const corner = Radius.circular(LSpace.s5);
    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 560,
          maxHeight: (media.size.height - keyboard) * 0.92 + keyboard,
        ),
        child: Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: route.title,
          child: ClipRRect(
            key: _card,
            borderRadius: const BorderRadius.only(
              topLeft: corner,
              topRight: corner,
            ),
            child: ColoredBox(
              color: colors.surface,
              child: DefaultTextStyle(
                style: theme.type.body.copyWith(color: colors.ink),
                child: IconTheme(
                  data: IconThemeData(color: colors.ink, size: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        excludeFromSemantics: true,
                        onVerticalDragUpdate: _drag,
                        onVerticalDragEnd: _drop,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            LSpace.s4,
                            LSpace.s2,
                            LSpace.s4,
                            LSpace.s3,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Center(
                                child: SizedBox(
                                  width: 44,
                                  height: 5,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: colors.lineStrong,
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: LSpace.s3),
                              Semantics(
                                header: true,
                                child: Text(
                                  route.title,
                                  style: theme.type.heading.copyWith(
                                    color: colors.ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Flexible(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(
                            LSpace.s4,
                            0,
                            LSpace.s4,
                            LSpace.s4,
                          ),
                          child: route.builder(context),
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.surfaceRaised,
                          border: Border(top: BorderSide(color: colors.line)),
                        ),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            LSpace.s4,
                            LSpace.s3,
                            LSpace.s4,
                            LSpace.s3 +
                                (keyboard > 0
                                    ? keyboard
                                    : media.padding.bottom),
                          ),
                          child: Row(
                            textDirection: right
                                ? TextDirection.ltr
                                : TextDirection.rtl,
                            mainAxisAlignment: MainAxisAlignment.end,
                            spacing: LSpace.s2,
                            children: [
                              Flexible(
                                child: LButton.quiet(
                                  label:
                                      route.closeLabel ??
                                      Luwes.stringsOf(context).close,
                                  onPressed: () => Navigator.of(context).pop(),
                                ),
                              ),
                              if (route.primary != null)
                                Flexible(child: route.primary!(context)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Asks before something that cannot be taken back. Completes with true only
/// when people confirm.
///
/// For everything that can be taken back, do it and offer [LUndo].
///
/// The safe answer is closest to the thumb, and the other one can only be
/// pressed after [wait]. In security dialogs on computers, holding people back
/// for a moment made an informed decision two to three times more likely
/// (Bravo-Lillo et al. 2013, https://doi.org/10.1145/2501604.2501610).
Future<bool> showLConfirm(
  BuildContext context, {
  required String title,
  required String consequence,
  required String confirmLabel,
  String? cancelLabel,
  bool danger = false,
  Duration wait = const Duration(seconds: 1),
}) async {
  final answer = await showLSheet<bool>(
    context,
    title: title,
    closeLabel: cancelLabel ?? Luwes.stringsOf(context).cancel,
    builder: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: LSpace.s4,
      children: [
        Text(consequence),
        _Held(
          wait: wait,
          builder: (context, ready) {
            final confirm = ready
                ? () => Navigator.of(context).pop(true)
                : null;
            return danger
                ? LButton.danger(
                    label: confirmLabel,
                    expand: true,
                    onPressed: confirm,
                  )
                : LButton(
                    label: confirmLabel,
                    expand: true,
                    onPressed: confirm,
                  );
          },
        ),
      ],
    ),
  );
  return answer ?? false;
}

/// Becomes ready after a moment.
class _Held extends StatefulWidget {
  const _Held({required this.wait, required this.builder});

  final Duration wait;
  final Widget Function(BuildContext context, bool ready) builder;

  @override
  State<_Held> createState() => _HeldState();
}

class _HeldState extends State<_Held> {
  Timer? _timer;
  late bool _ready = widget.wait == Duration.zero;

  @override
  void initState() {
    super.initState();
    if (_ready) return;
    _timer = Timer(widget.wait, () => setState(() => _ready = true));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _ready);
}

/// One line in [showLActions].
@immutable
class LAction {
  /// Creates an action.
  const LAction({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.danger = false,
  });

  /// A verb with its object, such as "Copy link".
  final String label;

  /// Often one of [LIcons].
  final Widget icon;

  /// Called after the sheet has closed.
  final VoidCallback onPressed;

  /// Whether it deletes something.
  final bool danger;
}

/// Opens a list of things to do with one item. The last one is closest to the
/// thumb, so put the most used action there.
Future<void> showLActions(
  BuildContext context, {
  required String title,
  required List<LAction> actions,
}) async {
  final chosen = await showLSheet<LAction>(
    context,
    title: title,
    builder: (context) {
      final colors = Luwes.of(context).colors;
      return LGroup(
        children: [
          for (final action in actions)
            LRow(
              title: action.label,
              leading: IconTheme.merge(
                data: IconThemeData(
                  color: action.danger ? colors.danger : colors.ink,
                ),
                child: action.icon,
              ),
              onPressed: () => Navigator.of(context).pop(action),
            ),
        ],
      );
    },
  );
  chosen?.onPressed();
}
