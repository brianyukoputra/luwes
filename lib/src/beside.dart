import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The places in a [Beside], in reading order.
enum BesideSlot {
  /// The short text at the start.
  before,

  /// What takes the rest of the width.
  child,

  /// The short text at the end.
  after,
}

/// Puts short texts beside something that takes the rest of the width.
///
/// A [Row] gives a text all the width it asks for, so a long one, or a large
/// text size, pushes past the edge. Here one text gets half of the width at
/// most, and two get a third each.
class Beside
    extends SlottedMultiChildRenderObjectWidget<BesideSlot, RenderBox> {
  /// Places [child] between [before] and [after], with [gap] between them.
  const Beside({
    super.key,
    required this.child,
    this.before,
    this.after,
    required this.gap,
    this.top = false,
  });

  /// Takes the width that the texts leave.
  final Widget child;

  /// At the start. Takes the width it needs, up to its share.
  final Widget? before;

  /// At the end. Takes the width it needs, up to its share.
  final Widget? after;

  /// The space between them.
  final double gap;

  /// Whether all of them start at the top. Otherwise they are centered.
  final bool top;

  @override
  Iterable<BesideSlot> get slots => BesideSlot.values;

  @override
  Widget? childForSlot(BesideSlot slot) => switch (slot) {
    BesideSlot.before => before,
    BesideSlot.child => child,
    BesideSlot.after => after,
  };

  @override
  RenderBeside createRenderObject(BuildContext context) =>
      RenderBeside(gap, top: top, direction: Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderBeside renderObject) =>
      renderObject.update(gap, top: top, direction: Directionality.of(context));
}

/// Lays out a [Beside].
class RenderBeside extends RenderBox
    with SlottedContainerRenderObjectMixin<BesideSlot, RenderBox> {
  /// Creates the layout.
  RenderBeside(this._gap, {required this._top, required this._direction});

  double _gap;
  bool _top;
  TextDirection _direction;

  /// Changes how they are placed.
  void update(
    double gap, {
    required bool top,
    required TextDirection direction,
  }) {
    if (gap == _gap && top == _top && direction == _direction) return;
    _gap = gap;
    _top = top;
    _direction = direction;
    markNeedsLayout();
  }

  @override
  Iterable<RenderBox> get children => [
    for (final slot in BesideSlot.values) ?childForSlot(slot),
  ];

  RenderBox? get _child => childForSlot(BesideSlot.child);

  /// The short texts.
  Iterable<RenderBox> get _texts => [
    ?childForSlot(BesideSlot.before),
    ?childForSlot(BesideSlot.after),
  ];

  /// The most a text may take of [width].
  double _share(double width) {
    final count = _texts.length;
    return math.max(0, (width - count * _gap) / (count + 1));
  }

  /// Measures the texts first, so that the child gets what they leave.
  Map<RenderBox, Size> _measure(double width, ChildLayouter layout) {
    final share = _share(width);
    final sizes = {
      for (final text in _texts)
        text: layout(text, BoxConstraints(maxWidth: share)),
    };
    final taken = sizes.values.fold(
      0.0,
      (sum, size) => sum + size.width + _gap,
    );
    if (_child case final child?) {
      final left = math.max(0.0, width - taken);
      sizes[child] = layout(child, BoxConstraints(maxWidth: left));
    }
    return sizes;
  }

  Size _around(BoxConstraints constraints, Iterable<Size> sizes) {
    var width = _gap * (sizes.length - 1), height = 0.0;
    for (final size in sizes) {
      width += size.width;
      height = math.max(height, size.height);
    }
    if (constraints.hasBoundedWidth) width = constraints.maxWidth;
    return constraints.constrain(Size(width, height));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => _around(
    constraints,
    _measure(constraints.maxWidth, ChildLayoutHelper.dryLayoutChild).values,
  );

  @override
  void performLayout() {
    size = _around(
      constraints,
      _measure(constraints.maxWidth, ChildLayoutHelper.layoutChild).values,
    );
    final before = childForSlot(BesideSlot.before);
    for (final child in children) {
      // From the start: before, then the child. The last one ends at the end.
      final start = child == before
          ? 0.0
          : child == _child
          ? (before == null ? 0.0 : before.size.width + _gap)
          : size.width - child.size.width;
      (child.parentData! as BoxParentData).offset = Offset(
        _direction == TextDirection.ltr
            ? start
            : size.width - start - child.size.width,
        _top ? 0 : (size.height - child.size.height) / 2,
      );
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) => children.fold(
    _gap * (children.length - 1),
    (sum, child) => sum + child.getMinIntrinsicWidth(height),
  );

  @override
  double computeMaxIntrinsicWidth(double height) => children.fold(
    _gap * (children.length - 1),
    (sum, child) => sum + child.getMaxIntrinsicWidth(height),
  );

  @override
  double computeMinIntrinsicHeight(double width) {
    final share = _share(width);
    var left = width, height = 0.0;
    for (final text in _texts) {
      final wanted = text.getMaxIntrinsicWidth(double.infinity);
      final given = math.min(wanted, share);
      left -= given + _gap;
      height = math.max(height, text.getMinIntrinsicHeight(given));
    }
    return math.max(
      height,
      _child?.getMinIntrinsicHeight(math.max(0, left)) ?? 0,
    );
  }

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(
        child,
        offset + (child.parentData! as BoxParentData).offset,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in children) {
      final hit = result.addWithPaintOffset(
        offset: (child.parentData! as BoxParentData).offset,
        position: position,
        hitTest: (result, at) => child.hitTest(result, position: at),
      );
      if (hit) return true;
    }
    return false;
  }
}
