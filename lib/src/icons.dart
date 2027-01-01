import 'package:flutter/widgets.dart';

import 'scope.dart';

/// A line icon drawn from SVG path data in a 24 x 24 box.
///
/// It takes its size and color from the nearest [IconTheme], like [Icon] does,
/// so the two can be mixed. Components always show a label beside or under an
/// icon: people do much worse with icons alone the first time (Wiedenbeck
/// 1999, https://doi.org/10.1080/014492999119129).
class LIcon extends StatelessWidget {
  /// Creates an icon from [path], such as `M5 12H19`.
  const LIcon(
    this.path, {
    super.key,
    this.size,
    this.color,
    this.strokeWidth = 2,
    this.semanticLabel,
  });

  /// SVG path data. Understands M, L, H, V, C, S, A and Z, upper and lower case.
  final String path;

  /// Width and height. Defaults to the icon theme, then 24.
  final double? size;

  /// Line color. Defaults to the icon theme, then the theme's ink.
  final Color? color;

  /// Line width in the 24 x 24 box.
  final double strokeWidth;

  /// Read by screen readers. Leave it out when a label is next to the icon.
  final String? semanticLabel;

  static final Map<String, Path> _cache = {};

  /// The parsed outline in the 24 x 24 box.
  Path get outline => _cache[path] ??= _parse(path);

  @override
  Widget build(BuildContext context) {
    final theme = context
        .dependOnInheritedWidgetOfExactType<IconTheme>()
        ?.data
        .resolve(context);
    final box = size ?? theme?.size ?? 24;
    final paint = CustomPaint(
      size: Size.square(box),
      painter: _IconPainter(
        outline,
        color ?? theme?.color ?? Luwes.of(context).colors.ink,
        strokeWidth,
      ),
    );
    return semanticLabel == null
        ? ExcludeSemantics(child: paint)
        : Semantics(label: semanticLabel, image: true, child: paint);
  }
}

class _IconPainter extends CustomPainter {
  const _IconPainter(this.path, this.color, this.strokeWidth);

  final Path path;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.shortestSide / 24);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      path != old.path || color != old.color || strokeWidth != old.strokeWidth;
}

final RegExp _token = RegExp(r'[a-zA-Z]|[-+]?(?:\d*\.\d+|\d+)');

Path _parse(String data) {
  final tokens = [for (final m in _token.allMatches(data)) m[0]!];
  final path = Path();
  var i = 0, command = 'M';
  var x = 0.0, y = 0.0, startX = 0.0, startY = 0.0;
  // The last control point of a curve, mirrored by S.
  double? controlX, controlY;

  double number() => double.parse(tokens[i++]);

  while (i < tokens.length) {
    if (tokens[i].contains(RegExp('[a-zA-Z]'))) command = tokens[i++];
    final relative = command == command.toLowerCase();
    final dx = relative ? x : 0.0, dy = relative ? y : 0.0;
    double? nextControlX, nextControlY;
    switch (command.toUpperCase()) {
      case 'M':
        x = number() + dx;
        y = number() + dy;
        path.moveTo(x, y);
        startX = x;
        startY = y;
        // Further pairs after a move are lines.
        command = relative ? 'l' : 'L';
      case 'L':
        x = number() + dx;
        y = number() + dy;
        path.lineTo(x, y);
      case 'H':
        x = number() + dx;
        path.lineTo(x, y);
      case 'V':
        y = number() + dy;
        path.lineTo(x, y);
      case 'C' || 'S':
        final smooth = command.toUpperCase() == 'S';
        final x1 = smooth ? 2 * x - (controlX ?? x) : number() + dx;
        final y1 = smooth ? 2 * y - (controlY ?? y) : number() + dy;
        final x2 = number() + dx, y2 = number() + dy;
        x = number() + dx;
        y = number() + dy;
        path.cubicTo(x1, y1, x2, y2, x, y);
        nextControlX = x2;
        nextControlY = y2;
      case 'A':
        final radius = Radius.elliptical(number(), number());
        final rotation = number();
        final largeArc = number() == 1, clockwise = number() == 1;
        x = number() + dx;
        y = number() + dy;
        path.arcToPoint(
          Offset(x, y),
          radius: radius,
          rotation: rotation,
          largeArc: largeArc,
          clockwise: clockwise,
        );
      case 'Z':
        path.close();
        x = startX;
        y = startY;
      default:
        throw FormatException('Unknown path command "$command"', data);
    }
    controlX = nextControlX;
    controlY = nextControlY;
  }
  return path;
}

/// Line icons that share one weight and round ends.
abstract final class LIcons {
  /// Something is wrong or needs care.
  static const Widget alert = LIcon(
    'M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0M12 7.5V13M12 16.5h.01',
  );

  /// Go back.
  static const Widget back = LIcon('M19 12H5M11 6L5 12L11 18');

  /// Notifications.
  static const Widget bell = LIcon(
    'M6 16V11a6 6 0 0 1 12 0V16L19.5 18H4.5L6 16ZM10 21H14',
  );

  /// Save for later.
  static const Widget bookmark = LIcon('M6.5 4H17.5V20L12 16L6.5 20V4Z');

  /// A date.
  static const Widget calendar = LIcon(
    'M4 6H20V20H4V6ZM4 10.5H20M8.5 3.5V7.5M15.5 3.5V7.5',
  );

  /// Take a photo.
  static const Widget camera = LIcon(
    'M4 8H7.5L9 5.5H15L16.5 8H20V19H4V8Z'
    'M8.8 13a3.2 3.2 0 1 0 6.4 0a3.2 3.2 0 1 0 -6.4 0',
  );

  /// Things to buy.
  static const Widget cart = LIcon(
    'M3 4.5H5.5L8 15.5H18L20 7.5H6.2'
    'M8.5 19.5a1 1 0 1 0 2 0a1 1 0 1 0 -2 0M15.5 19.5a1 1 0 1 0 2 0a1 1 0 1 0 -2 0',
  );

  /// Reports and numbers.
  static const Widget chart = LIcon('M5 20V12M12 20V4M19 20V15');

  /// Done or selected.
  static const Widget check = LIcon('M5 12.5L9.5 17L19 7.5');

  /// Opens downwards.
  static const Widget chevronDown = LIcon('M5 9L12 16L19 9');

  /// Leads to another screen on the left.
  static const Widget chevronLeft = LIcon('M15 5L8 12L15 19');

  /// Leads to another screen.
  static const Widget chevronRight = LIcon('M9 5L16 12L9 19');

  /// Opens upwards.
  static const Widget chevronUp = LIcon('M5 15L12 8L19 15');

  /// A time.
  static const Widget clock = LIcon(
    'M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0M12 7V12L15.5 14.5',
  );

  /// Close or remove.
  static const Widget close = LIcon('M6 6L18 18M18 6L6 18');

  /// Copy.
  static const Widget copy = LIcon('M9 9H20V20H9V9ZM15 9V4H4V15H9');

  /// Save to the device.
  static const Widget download = LIcon(
    'M12 4V15M7 10.5L12 15.5L17 10.5M4.5 20H19.5',
  );

  /// Change something.
  static const Widget edit = LIcon(
    'M4 20L5 15.5L16 4.5L19.5 8L8.5 19L4 20ZM13.5 7L17 10.5',
  );

  /// Show.
  static const Widget eye = LIcon(
    'M2.5 12C5 7.5 8.3 5.5 12 5.5S19 7.5 21.5 12C19 16.5 15.7 18.5 12 18.5'
    'S5 16.5 2.5 12ZM9 12a3 3 0 1 0 6 0a3 3 0 1 0 -6 0',
  );

  /// Hide.
  static const Widget eyeOff = LIcon(
    'M2.5 12C5 7.5 8.3 5.5 12 5.5S19 7.5 21.5 12C19 16.5 15.7 18.5 12 18.5'
    'S5 16.5 2.5 12ZM4.5 4.5L19.5 19.5',
  );

  /// Narrow a list.
  static const Widget filter = LIcon(
    'M4 7H13.5M18.5 7H20M4 17H5.5M10.5 17H20'
    'M13.5 7a2.5 2.5 0 1 0 5 0a2.5 2.5 0 1 0 -5 0'
    'M5.5 17a2.5 2.5 0 1 0 5 0a2.5 2.5 0 1 0 -5 0',
  );

  /// Go on.
  static const Widget forward = LIcon('M5 12H19M13 6L19 12L13 18');

  /// Like.
  static const Widget heart = LIcon(
    'M12 20L4.8 12.6A4.6 4.6 0 0 1 11.4 6.2L12 6.8L12.6 6.2'
    'A4.6 4.6 0 0 1 19.2 12.6L12 20Z',
  );

  /// The first screen.
  static const Widget home = LIcon(
    'M4 11L12 4L20 11V20H14.5V14.5H9.5V20H4V11Z',
  );

  /// A picture.
  static const Widget image = LIcon(
    'M4 5H20V19H4V5ZM4 16L9 11L13 15L15.5 12.5L20 17M15.5 9h.01',
  );

  /// More about something.
  static const Widget info = LIcon(
    'M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0M12 11V16.5M12 7.5h.01',
  );

  /// Private or secure.
  static const Widget lock = LIcon(
    'M5.5 10.5H18.5V20.5H5.5V10.5ZM8 10.5V7.5a4 4 0 0 1 8 0V10.5',
  );

  /// Email.
  static const Widget mail = LIcon('M3.5 6H20.5V18H3.5V6ZM4 6.5L12 13L20 6.5');

  /// All destinations.
  static const Widget menu = LIcon('M4 7H20M4 12H20M4 17H20');

  /// Fewer.
  static const Widget minus = LIcon('M5 12H19');

  /// Other destinations or actions.
  static const Widget more = LIcon(
    'M5 12h.01M12 12h.01M19 12h.01',
    strokeWidth: 3.4,
  );

  /// Pause.
  static const Widget pause = LIcon('M8 5V19M16 5V19');

  /// One person.
  static const Widget person = LIcon(
    'M8 8a4 4 0 1 0 8 0a4 4 0 1 0 -8 0'
    'M4.5 20.5c1 -3.7 4 -5.5 7.5 -5.5s6.5 1.8 7.5 5.5',
  );

  /// Call.
  static const Widget phone = LIcon(
    'M6 3.5H9.5L11 8L8.8 9.6A11 11 0 0 0 14.4 15.2L16 13L20.5 14.5V18'
    'A2.5 2.5 0 0 1 18 20.5C10 20.5 3.5 14 3.5 6A2.5 2.5 0 0 1 6 3.5Z',
  );

  /// A place.
  static const Widget pin = LIcon(
    'M12 21C8 16.5 5.5 13.3 5.5 10a6.5 6.5 0 0 1 13 0C18.5 13.3 16 16.5 12 21Z'
    'M9.6 10a2.4 2.4 0 1 0 4.8 0a2.4 2.4 0 1 0 -4.8 0',
  );

  /// Play.
  static const Widget play = LIcon('M7 4.5L19 12L7 19.5V4.5Z');

  /// Add or create.
  static const Widget plus = LIcon('M12 5V19M5 12H19');

  /// A bill or invoice.
  static const Widget receipt = LIcon(
    'M6 3H18V21L15 19L12 21L9 19L6 21V3ZM9.5 8H14.5M9.5 12H14.5',
  );

  /// Load again.
  static const Widget refresh = LIcon(
    'M19.5 12a7.5 7.5 0 1 1 -2.2 -5.3L19.5 9M19.5 4V9H14.5',
  );

  /// Find.
  static const Widget search = LIcon(
    'M4.5 11a6.5 6.5 0 1 0 13 0a6.5 6.5 0 1 0 -13 0M16 16L20.5 20.5',
  );

  /// Send.
  static const Widget send = LIcon('M21 3L10 14M21 3L14 21L10 14L3 10L21 3Z');

  /// Preferences.
  static const Widget settings = LIcon(
    'M6 4V9M6 14V20M3.5 11.5a2.5 2.5 0 1 0 5 0a2.5 2.5 0 1 0 -5 0'
    'M18 4V12M18 17V20M15.5 14.5a2.5 2.5 0 1 0 5 0a2.5 2.5 0 1 0 -5 0'
    'M12 4V20',
  );

  /// Send to another app or person.
  static const Widget share = LIcon(
    'M12 15V4M8 7.5L12 3.5L16 7.5M7 11.5H5V20.5H19V11.5H17',
  );

  /// Favorite or rating.
  static const Widget star = LIcon(
    'M12 3.5L14.6 9L20.5 9.8L16.2 13.9L17.3 19.8L12 17L6.7 19.8L7.8 13.9'
    'L3.5 9.8L9.4 9L12 3.5Z',
  );

  /// A price or offer.
  static const Widget tag = LIcon(
    'M4 4H12L20.5 12.5L12.5 20.5L4 12V4ZM8.5 8.5h.01',
  );

  /// Delete.
  static const Widget trash = LIcon(
    'M4 7H20M9 7V4H15V7M6.5 7L7.5 20H16.5L17.5 7',
  );

  /// Take back.
  static const Widget undo = LIcon(
    'M8.5 4L4.5 8L8.5 12M4.5 8H14a5.5 5.5 0 0 1 0 11H9',
  );

  /// Put online.
  static const Widget upload = LIcon(
    'M12 16V5M7 9.5L12 4.5L17 9.5M4.5 20H19.5',
  );

  /// Every icon by name, for galleries and tests.
  static const Map<String, Widget> all = {
    'alert': alert,
    'back': back,
    'bell': bell,
    'bookmark': bookmark,
    'calendar': calendar,
    'camera': camera,
    'cart': cart,
    'chart': chart,
    'check': check,
    'chevronDown': chevronDown,
    'chevronLeft': chevronLeft,
    'chevronRight': chevronRight,
    'chevronUp': chevronUp,
    'clock': clock,
    'close': close,
    'copy': copy,
    'download': download,
    'edit': edit,
    'eye': eye,
    'eyeOff': eyeOff,
    'filter': filter,
    'forward': forward,
    'heart': heart,
    'home': home,
    'image': image,
    'info': info,
    'lock': lock,
    'mail': mail,
    'menu': menu,
    'minus': minus,
    'more': more,
    'pause': pause,
    'person': person,
    'phone': phone,
    'pin': pin,
    'play': play,
    'plus': plus,
    'receipt': receipt,
    'refresh': refresh,
    'search': search,
    'send': send,
    'settings': settings,
    'share': share,
    'star': star,
    'tag': tag,
    'trash': trash,
    'undo': undo,
    'upload': upload,
  };
}
