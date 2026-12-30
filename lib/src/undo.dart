import 'package:flutter/widgets.dart';

import 'button.dart';
import 'icons.dart';
import 'scope.dart';
import 'stripes.dart';
import 'tokens.dart';

/// Offers to take back what was just done, in place of asking first.
///
/// People get used to accepting dialogs without reading them: a study with
/// 80,000 users found exactly that (Böhme & Köpsell 2010,
/// https://doi.org/10.1145/1753326.1753689). It did not test undo itself, so
/// this rule rests on indirect evidence.
///
/// ```dart
/// invoices.remove(invoice);
/// LUndo.show(
///   context,
///   message: '${invoice.client} invoice deleted',
///   onUndo: () => invoices.restore(invoice),
/// );
/// ```
///
/// For what truly cannot be taken back, such as sending money, ask with
/// showLConfirm instead.
abstract final class LUndo {
  /// Shows a bar above the dock of the current [LScreen] for 8 seconds.
  ///
  /// The bar follows people to the next screen. With a screen reader on, it
  /// stays until it is closed. A new message replaces the one before it.
  ///
  /// [onExpired] runs when the offer ends without being used. That is the
  /// moment to delete something for good.
  static void show(
    BuildContext context, {
    required String message,
    required VoidCallback onUndo,
    VoidCallback? onExpired,
  }) {
    LMessenger.of(context).show(
      LMessage(message, onUndo, onExpired),
      stay: MediaQuery.maybeAccessibleNavigationOf(context) ?? false,
    );
  }

  /// Ends the offer now, as if its time had run out.
  static void close(BuildContext context) => LMessenger.of(context).expire();
}

/// One offer to undo.
class LMessage {
  /// Creates an offer.
  const LMessage(this.text, this.onUndo, this.onExpired);

  /// What was done.
  final String text;

  /// Takes it back.
  final VoidCallback onUndo;

  /// Runs when the offer ends unused.
  final VoidCallback? onExpired;
}

/// Keeps the current offer for every screen below a [Luwes].
class LMessenger extends ChangeNotifier {
  /// Creates a messenger that counts time with [vsync].
  LMessenger(TickerProvider vsync)
    : time = AnimationController(
        vsync: vsync,
        duration: LTiming.undo,
        // Less motion must not mean less time to undo.
        animationBehavior: AnimationBehavior.preserve,
      ) {
    time.addStatusListener((status) {
      if (status.isCompleted) expire();
    });
  }

  /// The messenger of the nearest [Luwes].
  static LMessenger of(BuildContext context) {
    final messenger = Luwes.messengerOf(context);
    if (messenger != null) return messenger;
    throw FlutterError.fromParts([
      ErrorSummary('LUndo needs a Luwes above the navigator.'),
      ErrorHint(
        'Wrap the app: MaterialApp(builder: (context, child) => '
        'Luwes(child: child!)).',
      ),
    ]);
  }

  /// How much of the time has passed, from 0 to 1.
  final AnimationController time;

  /// The current offer.
  LMessage? get current => _current;
  LMessage? _current;

  /// Whether it waits to be closed.
  bool get stays => _stays;
  bool _stays = false;

  /// Screens that can show it.
  int hosts = 0;

  /// Shows a new offer. The one before it expires.
  void show(LMessage message, {required bool stay}) {
    assert(hosts > 0, 'LUndo.show needs an LScreen to show the bar on.');
    _current?.onExpired?.call();
    _current = message;
    _stays = stay;
    time.value = 0;
    if (!stay) time.forward();
    notifyListeners();
  }

  /// Takes the last action back.
  void undo() {
    final message = _current;
    _clear();
    message?.onUndo();
  }

  /// Ends the offer without using it.
  void expire() {
    final message = _current;
    _clear();
    message?.onExpired?.call();
  }

  void _clear() {
    _current = null;
    time.stop();
    notifyListeners();
  }

  @override
  void dispose() {
    _current?.onExpired?.call();
    time.dispose();
    super.dispose();
  }
}

/// The place on an [LScreen] where the bar appears.
class LMessageHost extends StatefulWidget {
  /// Creates a host.
  const LMessageHost({super.key});

  @override
  State<LMessageHost> createState() => _LMessageHostState();
}

class _LMessageHostState extends State<LMessageHost> {
  LMessenger? _messenger;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final messenger = Luwes.messengerOf(context);
    if (messenger == _messenger) return;
    _messenger?.hosts--;
    _messenger = messenger;
    messenger?.hosts++;
  }

  @override
  void dispose() {
    _messenger?.hosts--;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final messenger = _messenger;
    final onTop = ModalRoute.isCurrentOf(context) ?? true;
    if (messenger == null || !onTop) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: messenger,
      builder: (context, _) {
        final message = messenger.current;
        return AnimatedSwitcher(
          duration: lessMotion(context) ? Duration.zero : LTiming.enter,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: animation.drive(
                Tween(
                  begin: const Offset(0, 0.4),
                  end: Offset.zero,
                ).chain(CurveTween(curve: Curves.easeOut)),
              ),
              child: child,
            ),
          ),
          child: message == null
              ? const SizedBox.shrink()
              : _UndoBar(
                  key: ObjectKey(message),
                  message: message,
                  messenger: messenger,
                ),
        );
      },
    );
  }
}

class _UndoBar extends StatelessWidget {
  const _UndoBar({super.key, required this.message, required this.messenger});

  final LMessage message;
  final LMessenger messenger;

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    final colors = theme.colors;
    final strings = Luwes.stringsOf(context);
    final corners = Luwes.cornersOf(context);
    final right = Luwes.handOf(context) == LHand.right;
    return Padding(
      padding: const EdgeInsets.fromLTRB(LSpace.s4, 0, LSpace.s4, LSpace.s3),
      child: Semantics(
        container: true,
        liveRegion: true,
        child: ClipRRect(
          borderRadius: corners,
          child: ColoredBox(
            color: colors.action,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.all(LSpace.s2),
                  child: Row(
                    textDirection: right
                        ? TextDirection.ltr
                        : TextDirection.rtl,
                    spacing: LSpace.s2,
                    children: [
                      if (messenger.stays)
                        LIconButton(
                          icon: LIcons.close,
                          label: strings.close,
                          color: colors.onAction,
                          onPressed: messenger.expire,
                        ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: LSpace.s2,
                          ),
                          child: Text(
                            message.text,
                            textAlign: right ? TextAlign.left : TextAlign.right,
                            style: theme.type.body.copyWith(
                              color: colors.onAction,
                            ),
                          ),
                        ),
                      ),
                      LButton.active(
                        label: strings.undo,
                        icon: LIcons.undo,
                        onPressed: messenger.undo,
                      ),
                    ],
                  ),
                ),
                if (!messenger.stays && !lessMotion(context))
                  AnimatedBuilder(
                    animation: messenger.time,
                    builder: (context, _) => Align(
                      alignment: right
                          ? Alignment.centerLeft
                          : Alignment.centerRight,
                      child: FractionallySizedBox(
                        widthFactor: 1 - messenger.time.value,
                        child: SizedBox(
                          height: 4,
                          child: ColoredBox(color: colors.active),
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
  }
}
