import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'scope.dart';
import 'tokens.dart';

/// Draws over a running app what is hard to press with one hand.
///
/// It works on any Flutter app, also one without Luwes:
///
/// ```dart
/// void main() => runApp(const LAudit(child: MyApp()));
/// ```
///
/// Targets smaller than 9.2 mm get a solid outline with their size. Targets
/// out of comfortable reach get a dashed one. It only shows in debug mode.
///
/// The reach arcs are a simple illustration, not a measurement. For a measured
/// model see Bergström-Lehtovirta & Oulasvirta (2014),
/// https://doi.org/10.1145/2556288.2557354
class LAudit extends StatefulWidget {
  /// Creates an audit over [child].
  const LAudit({
    super.key,
    this.enabled = true,
    this.hand = LHand.right,
    this.showReach = true,
    required this.child,
  });

  /// Whether it shows.
  final bool enabled;

  /// The hand the reach is drawn for.
  final LHand hand;

  /// Whether the reach arcs and what lies outside them show.
  final bool showReach;

  /// The app.
  final Widget child;

  @override
  State<LAudit> createState() => _LAuditState();
}

/// One thing that can be pressed.
@immutable
class AuditTarget {
  /// Creates a target.
  const AuditTarget(
    this.label,
    this.rect, {
    required this.far,
    this.cut = false,
  });

  /// What screen readers call it.
  final String label;

  /// Where it is.
  final Rect rect;

  /// Whether it is out of comfortable reach.
  final bool far;

  /// Whether only a part of it is in sight because it is scrolled halfway out,
  /// so that its real size is not known.
  final bool cut;

  /// Its shorter side in millimeters.
  double get millimeters => LTarget.toMillimeters(rect.shortestSide);

  /// Whether it is smaller than 9.2 mm.
  bool get small => !cut && rect.shortestSide < LTarget.base - 0.5;

  @override
  bool operator ==(Object other) =>
      other is AuditTarget &&
      other.label == label &&
      other.rect == rect &&
      other.far == far &&
      other.cut == cut;

  @override
  int get hashCode => Object.hash(label, rect, far, cut);
}

/// Where the thumb is and how far it goes, in logical pixels.
@visibleForTesting
class AuditReach {
  /// Creates a reach for a screen and a hand.
  AuditReach(Size screen, LHand hand)
    : base = Offset(
        hand == LHand.right ? screen.width + _mm(4) : -_mm(4),
        screen.height - _mm(30),
      );

  /// The base of the thumb, 3 cm from the bottom and just outside the edge.
  final Offset base;

  /// Reached without moving the hand.
  static final double near = _mm(62);

  /// Reached by stretching.
  static final double far = _mm(86);

  static double _mm(double value) => LTarget.fromMillimeters(value);

  /// Whether the center of [rect] can be reached without stretching.
  bool covers(Rect rect) => (rect.center - base).distance <= near;
}

class _LAuditState extends State<LAudit> {
  SemanticsHandle? _semantics;
  List<AuditTarget> _targets = const [];
  bool _watching = false;

  bool get _on => kDebugMode && widget.enabled;

  @override
  void initState() {
    super.initState();
    _update();
  }

  @override
  void didUpdateWidget(LAudit old) {
    super.didUpdateWidget(old);
    _update();
  }

  void _update() {
    if (!_on) {
      _semantics?.dispose();
      _semantics = null;
      return;
    }
    _semantics ??= SemanticsBinding.instance.ensureSemantics();
    if (_watching) return;
    _watching = true;
    WidgetsBinding.instance.addPostFrameCallback(_look);
  }

  @override
  void dispose() {
    _semantics?.dispose();
    super.dispose();
  }

  /// Runs after every frame, without asking for new ones.
  void _look(Duration _) {
    if (!mounted || !_on) {
      _watching = false;
      return;
    }
    final found = _find();
    if (!listEquals(found, _targets)) setState(() => _targets = found);
    WidgetsBinding.instance.addPostFrameCallback(_look);
  }

  List<AuditTarget> _find() {
    final box = context.findRenderObject();
    final root = box?.owner?.semanticsOwner?.rootSemanticsNode;
    if (root == null) return const [];
    final ratio = View.of(context).devicePixelRatio;
    final screen = Offset.zero & (box! as RenderBox).size;
    final reach = AuditReach(screen.size, widget.hand);
    final targets = <AuditTarget>[];

    void visit(SemanticsNode node, Matrix4 above, Rect? scroller) {
      final transform = node.transform == null
          ? above
          : above.multiplied(node.transform!);
      final data = node.getSemanticsData();
      final flags = data.flagsCollection;
      final physical = MatrixUtils.transformRect(transform, node.rect);
      final rect = Rect.fromLTRB(
        physical.left / ratio,
        physical.top / ratio,
        physical.right / ratio,
        physical.bottom / ratio,
      );
      if (data.hasAction(SemanticsAction.tap) &&
          !node.isMergedIntoParent &&
          !flags.isHidden) {
        // Barriers that cover the whole screen are not aimed at.
        final whole = rect.width >= screen.width && rect.height > 400;
        if (!whole && rect.overlaps(screen)) {
          targets.add(
            AuditTarget(
              data.label,
              rect,
              far: !reach.covers(rect),
              cut: scroller != null && _cutBy(scroller, rect),
            ),
          );
        }
      }
      if (!node.mergeAllDescendantsIntoThisNode) {
        final scrolls =
            data.scrollPosition != null &&
            data.scrollExtentMin != data.scrollExtentMax;
        node.visitChildren((child) {
          visit(child, transform, scrolls ? rect : scroller);
          return true;
        });
      }
    }

    visit(root, Matrix4.identity(), null);
    return targets;
  }

  /// Whether the shorter side of [rect] ends at an edge of [scroller].
  static bool _cutBy(Rect scroller, Rect rect) => rect.width >= rect.height
      ? rect.top <= scroller.top + 0.5 || rect.bottom >= scroller.bottom - 0.5
      : rect.left <= scroller.left + 0.5 || rect.right >= scroller.right - 0.5;

  @override
  Widget build(BuildContext context) {
    if (!_on) return widget.child;
    final small = _targets.where((t) => t.small).length;
    final far = _targets.where((t) => t.far).length;
    final summary = [
      '${_targets.length} targets',
      '$small under 9.2 mm',
      if (widget.showReach) '$far out of easy reach',
    ].join(', ');
    return Directionality(
      textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          widget.child,
          Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: CustomPaint(
                  painter: _AuditPainter(
                    targets: _targets,
                    hand: widget.hand,
                    showReach: widget.showReach,
                    summary: summary,
                    top: MediaQuery.maybePaddingOf(context)?.top ?? 0,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuditPainter extends CustomPainter {
  const _AuditPainter({
    required this.targets,
    required this.hand,
    required this.showReach,
    required this.summary,
    required this.top,
  });

  final List<AuditTarget> targets;
  final LHand hand;
  final bool showReach;
  final String summary;
  final double top;

  static const Color _reach = Color(0xFF6A5CF0);
  static const Color _bad = Color(0xFFD3341F);

  @override
  void paint(Canvas canvas, Size size) {
    if (showReach) {
      final reach = AuditReach(size, hand);
      canvas
        ..save()
        ..clipRect(Offset.zero & size)
        ..drawCircle(
          reach.base,
          AuditReach.near,
          Paint()..color = _reach.withValues(alpha: 0.1),
        );
      final line = Paint()
        ..color = _reach
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(reach.base, AuditReach.near, line);
      _dash(
        canvas,
        Path()..addOval(
          Rect.fromCircle(center: reach.base, radius: AuditReach.far),
        ),
        line,
      );
      canvas.restore();
    }
    for (final target in targets) {
      final far = showReach && target.far;
      if (!target.small && !far) continue;
      final outline = Path()
        ..addRRect(
          RRect.fromRectAndRadius(target.rect, const Radius.circular(8)),
        );
      final paint = Paint()
        ..color = _bad
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      if (target.small) {
        canvas.drawPath(outline, paint);
        _write(
          canvas,
          '${target.millimeters.toStringAsFixed(1)} mm',
          Offset(target.rect.left, target.rect.bottom + 2),
          size,
        );
      } else {
        _dash(canvas, outline, paint);
      }
    }
    _write(canvas, summary, Offset(8, top + 4), size);
  }

  static void _dash(Canvas canvas, Path path, Paint paint) {
    for (final line in path.computeMetrics()) {
      for (var at = 0.0; at < line.length; at += 14) {
        canvas.drawPath(line.extractPath(at, at + 8), paint);
      }
    }
  }

  static void _write(Canvas canvas, String text, Offset at, Size size) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontFamily: 'Plus Jakarta Sans',
          package: 'luwes',
          color: Color(0xFFFFFFFF),
          fontSize: 13,
          fontWeight: FontWeight.w700,
          decoration: TextDecoration.none,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width - 24);
    final left = math.max(
      4.0,
      math.min(at.dx, size.width - painter.width - 14),
    );
    final box = Rect.fromLTWH(
      left,
      math.min(at.dy, size.height - painter.height - 6),
      painter.width + 10,
      painter.height + 4,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(5)),
      Paint()..color = const Color(0xE61B2220),
    );
    painter
      ..paint(canvas, box.topLeft + const Offset(5, 2))
      ..dispose();
  }

  @override
  bool shouldRepaint(_AuditPainter old) =>
      !listEquals(targets, old.targets) ||
      hand != old.hand ||
      showReach != old.showReach ||
      summary != old.summary ||
      top != old.top;
}
