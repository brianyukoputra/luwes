import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Whether people asked for less motion.
bool lessMotion(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Writes progress from 0 to 1 as a whole percentage.
String percent(double value) => '${(value.clamp(0, 1) * 100).round()}%';

/// A fill whose stripes move back against the progress and slow down as it
/// nears the end.
///
/// Harrison, Yeo & Hudson (2010) measured that a bar like this feels 11%
/// shorter, https://doi.org/10.1145/1753326.1753556
class StripeFill extends StatefulWidget {
  /// A null [value] fills the whole width, for work of unknown length.
  const StripeFill({
    super.key,
    this.value,
    required this.color,
    required this.stripe,
  });

  /// Progress from 0 to 1.
  final double? value;

  /// The main fill.
  final Color color;

  /// The stripes on it.
  final Color stripe;

  @override
  State<StripeFill> createState() => _StripeFillState();
}

class _StripeFillState extends State<StripeFill>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final ValueNotifier<double> _offset = ValueNotifier(0);
  Duration _last = Duration.zero;

  void _tick(Duration elapsed) {
    final seconds = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    final speed = 80 - 64 * (widget.value ?? 0.5).clamp(0, 1);
    _offset.value = (_offset.value + speed * seconds) % _period;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = lessMotion(context);
    if (still && _ticker.isActive) _ticker.stop();
    if (!still && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _offset.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: _StripePainter(
        offset: _offset,
        value: widget.value,
        color: widget.color,
        stripe: widget.stripe,
      ),
    );
  }
}

/// Distance from one stripe to the next.
const double _period = 28;

class _StripePainter extends CustomPainter {
  _StripePainter({
    required this.offset,
    required this.value,
    required this.color,
    required this.stripe,
  }) : super(repaint: offset);

  final ValueNotifier<double> offset;
  final double? value;
  final Color color, stripe;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width * (value ?? 1).clamp(0.0, 1.0);
    if (width == 0) return;
    canvas.clipRect(Rect.fromLTWH(0, 0, width, size.height));
    canvas.drawPaint(Paint()..color = color);
    final paint = Paint()..color = stripe;
    final slant = size.height * 0.45;
    for (var x = -_period - offset.value; x < width + slant; x += _period) {
      canvas.drawPath(
        Path()
          ..moveTo(x + slant, 0)
          ..lineTo(x + slant + _period / 2, 0)
          ..lineTo(x + _period / 2, size.height)
          ..lineTo(x, size.height)
          ..close(),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_StripePainter old) =>
      value != old.value || color != old.color || stripe != old.stripe;
}
