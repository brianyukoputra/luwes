import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Stays at the top of a [CustomScrollView]. It is as tall as its child at
/// first, and shrinks while the page scrolls to leave room for the rest.
class ShrinkingHeader extends SingleChildRenderObjectWidget {
  const ShrinkingHeader({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderShrinkingHeader();
}

class _RenderShrinkingHeader extends RenderSliverSingleBoxAdapter {
  /// How much of the page below always shows.
  static const double _rest = 96;

  /// How small it gets.
  static const double _least = 180;

  /// How tall it was before the page scrolled.
  double _whole = 0;

  @override
  double childMainAxisPosition(RenderBox child) => 0;

  @override
  void performLayout() {
    final box = child!;
    final room = constraints.viewportMainAxisExtent;
    final scrolled = constraints.scrollOffset;
    final least = math.min(_least, room / 2);
    final most = scrolled > 0 ? _whole - scrolled : room - _rest;
    box.layout(
      constraints.asBoxConstraints(maxExtent: math.max(least, most)),
      parentUsesSize: true,
    );
    final height = box.size.height;
    if (scrolled <= 0) _whole = height;
    final shown = math.min(height, constraints.remainingPaintExtent);
    geometry = SliverGeometry(
      scrollExtent: _whole,
      paintExtent: shown,
      // The page slides below it once it cannot get smaller.
      layoutExtent: (_whole - scrolled).clamp(0, shown),
      maxPaintExtent: math.max(_whole, shown),
      maxScrollObstructionExtent: math.min(least, height),
      hasVisualOverflow: shown < height,
    );
  }
}
