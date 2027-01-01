import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'scope.dart';
import 'stripes.dart';
import 'theme.dart';

/// An app that uses only Luwes.
///
/// Inside a MaterialApp or CupertinoApp, put a [Luwes] in its `builder`
/// instead.
///
/// ```dart
/// void main() => runApp(
///   LuwesApp(title: 'Invoices', hand: savedHand, home: const InvoicesScreen()),
/// );
/// ```
class LuwesApp extends StatelessWidget {
  /// Creates an app with a navigator.
  const LuwesApp({
    super.key,
    this.title = '',
    this.theme,
    this.darkTheme,
    this.hand = LHand.right,
    this.density = LDensity.regular,
    this.strings = const LStrings(),
    required Widget this.home,
    this.routes = const {},
    this.onGenerateRoute,
    this.navigatorKey,
    this.navigatorObservers = const [],
    this.locale,
    this.localizationsDelegates,
    this.supportedLocales = const [Locale('en', 'US')],
    this.debugShowCheckedModeBanner = true,
  }) : routerConfig = null;

  /// Creates an app with a router, such as go_router. Return [LPage]s from its
  /// page builders.
  const LuwesApp.router({
    super.key,
    this.title = '',
    this.theme,
    this.darkTheme,
    this.hand = LHand.right,
    this.density = LDensity.regular,
    this.strings = const LStrings(),
    required RouterConfig<Object> this.routerConfig,
    this.locale,
    this.localizationsDelegates,
    this.supportedLocales = const [Locale('en', 'US')],
    this.debugShowCheckedModeBanner = true,
  }) : home = null,
       routes = const {},
       onGenerateRoute = null,
       navigatorKey = null,
       navigatorObservers = const [];

  /// Names the app in the task switcher.
  final String title;

  /// Colors and text styles. Null uses Spice.
  final LTheme? theme;

  /// Used while the platform is dark. Null uses [theme], and without one the
  /// dark Spice.
  final LTheme? darkTheme;

  /// The hand that holds the phone.
  final LHand hand;

  /// How large touch targets are.
  final LDensity density;

  /// Words components show on their own.
  final LStrings strings;

  /// The first screen.
  final Widget? home;

  /// Screens by name.
  final Map<String, WidgetBuilder> routes;

  /// Makes a route for a name that is not in [routes].
  final RouteFactory? onGenerateRoute;

  /// Reaches the navigator from outside the tree.
  final GlobalKey<NavigatorState>? navigatorKey;

  /// Watches screens open and close.
  final List<NavigatorObserver> navigatorObservers;

  /// The router of [LuwesApp.router].
  final RouterConfig<Object>? routerConfig;

  /// The language, or null to follow the platform.
  final Locale? locale;

  /// Translations.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// The languages the app has.
  final Iterable<Locale> supportedLocales;

  /// Whether debug builds show a banner in the corner.
  final bool debugShowCheckedModeBanner;

  Widget _scope(BuildContext context, Widget? child) {
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    return Luwes(
      theme: dark ? darkTheme ?? theme : theme,
      hand: hand,
      density: density,
      strings: strings,
      child: Builder(
        builder: (context) {
          final theme = Luwes.of(context);
          return ScrollConfiguration(
            behavior: const LScrollBehavior(),
            child: ColoredBox(
              color: theme.colors.surface,
              child: DefaultTextStyle(
                style: theme.type.body.copyWith(color: theme.colors.ink),
                child: child!,
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = (theme ?? LTheme.spice()).colors.action;
    final router = routerConfig;
    if (router != null) {
      return WidgetsApp.router(
        title: title,
        color: color,
        routerConfig: router,
        builder: _scope,
        locale: locale,
        localizationsDelegates: localizationsDelegates,
        supportedLocales: supportedLocales,
        debugShowCheckedModeBanner: debugShowCheckedModeBanner,
      );
    }
    return WidgetsApp(
      title: title,
      color: color,
      home: home,
      routes: routes,
      onGenerateRoute: onGenerateRoute,
      navigatorKey: navigatorKey,
      navigatorObservers: navigatorObservers,
      pageRouteBuilder: <T>(settings, builder) =>
          LPageRoute<T>(settings: settings, builder: builder),
      builder: _scope,
      locale: locale,
      localizationsDelegates: localizationsDelegates,
      supportedLocales: supportedLocales,
      debugShowCheckedModeBanner: debugShowCheckedModeBanner,
    );
  }
}

/// Opens a screen from the side. On iOS, swiping from the edge goes back.
class LPageRoute<T> extends PageRoute<T> {
  /// Creates a route.
  LPageRoute({super.settings, required this.builder, super.fullscreenDialog});

  /// Builds the screen.
  final WidgetBuilder builder;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 260);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: builder(context),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (lessMotion(context)) return child;
    final followsFinger = popGestureInProgress;
    final curve = CurveTween(
      curve: followsFinger ? Curves.linear : Curves.easeOutCubic,
    );
    final page = SlideTransition(
      textDirection: Directionality.of(context),
      position: secondaryAnimation.drive(
        Tween(begin: Offset.zero, end: const Offset(-0.25, 0)).chain(curve),
      ),
      child: SlideTransition(
        textDirection: Directionality.of(context),
        position: animation.drive(
          Tween(
            begin: fullscreenDialog ? const Offset(0, 1) : const Offset(1, 0),
            end: Offset.zero,
          ).chain(curve),
        ),
        child: child,
      ),
    );
    final swipes =
        !fullscreenDialog && defaultTargetPlatform == TargetPlatform.iOS;
    return swipes ? _SwipeBack<T>(route: this, child: page) : page;
  }

  AnimationController get _motion => controller!;
}

/// An [LPageRoute] for routers that work with pages.
class LPage<T> extends Page<T> {
  /// Creates a page.
  const LPage({super.key, super.name, super.arguments, required this.child});

  /// The screen.
  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) => LPageRoute<T>(
    settings: this,
    builder: (context) => (ModalRoute.settingsOf(context)! as LPage<T>).child,
  );
}

/// Lets a finger pull the screen away from its starting edge.
class _SwipeBack<T> extends StatefulWidget {
  const _SwipeBack({required this.route, required this.child});

  final LPageRoute<T> route;
  final Widget child;

  @override
  State<_SwipeBack<T>> createState() => _SwipeBackState<T>();
}

class _SwipeBackState<T> extends State<_SwipeBack<T>> {
  NavigatorState? _navigator;

  AnimationController get _motion => widget.route._motion;
  double get _way => Directionality.of(context) == TextDirection.rtl ? -1 : 1;

  void _start(DragStartDetails details) {
    if (!widget.route.popGestureEnabled) return;
    _navigator = widget.route.navigator?..didStartUserGesture();
  }

  void _move(DragUpdateDetails details) {
    if (_navigator == null) return;
    _motion.value -= _way * details.primaryDelta! / context.size!.width;
  }

  void _end(double velocity) {
    final navigator = _navigator;
    if (navigator == null) return;
    _navigator = null;
    final speed = _way * velocity / context.size!.width;
    // A flick decides by its direction, a slow pull by how far it went.
    final leave = speed.abs() >= 1 ? speed > 0 : _motion.value < 0.5;
    const duration = Duration(milliseconds: 220);
    if (leave) {
      navigator.pop();
      if (_motion.isAnimating) {
        _motion.animateBack(0, duration: duration, curve: Curves.easeOut);
      }
    } else {
      _motion.animateTo(1, duration: duration, curve: Curves.easeOut);
    }
    if (!_motion.isAnimating) return navigator.didStopUserGesture();
    late final AnimationStatusListener done;
    done = (status) {
      navigator.didStopUserGesture();
      _motion.removeStatusListener(done);
    };
    _motion.addStatusListener(done);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child,
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          width: 22,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            excludeFromSemantics: true,
            onHorizontalDragStart: _start,
            onHorizontalDragUpdate: _move,
            onHorizontalDragEnd: (details) => _end(details.primaryVelocity!),
            onHorizontalDragCancel: () => _end(0),
          ),
        ),
      ],
    );
  }
}

/// Scrolls the way each platform does, with a scrollbar on computers.
class LScrollBehavior extends ScrollBehavior {
  /// Creates the behavior.
  const LScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => switch (getPlatform(context)) {
    TargetPlatform.android ||
    TargetPlatform.fuchsia => StretchingOverscrollIndicator(
      axisDirection: details.direction,
      clipBehavior: details.decorationClipBehavior ?? Clip.hardEdge,
      child: child,
    ),
    _ => child,
  };

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => switch (getPlatform(context)) {
    TargetPlatform.linux ||
    TargetPlatform.macOS ||
    TargetPlatform.windows => RawScrollbar(
      controller: details.controller,
      thumbColor: Luwes.of(context).colors.lineStrong,
      thickness: 8,
      radius: const Radius.circular(4),
      child: child,
    ),
    _ => child,
  };
}
