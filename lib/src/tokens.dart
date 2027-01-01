/// Spacing steps, in logical pixels.
abstract final class LSpace {
  /// Icon to label.
  static const double s1 = 4;

  /// Smallest gap between buttons.
  static const double s2 = 8;

  /// Between items inside a row.
  static const double s3 = 12;

  /// Screen edge and card padding.
  static const double s4 = 16;

  /// Between groups.
  static const double s5 = 24;

  /// Between sections.
  static const double s6 = 40;
}

/// Corner radii.
abstract final class LRadius {
  /// Chips and small marks.
  static const double small = 10;

  /// The three regular corners of buttons, fields and cards.
  static const double regular = 14;

  /// The thumb corner: one bottom corner on the side of the holding hand.
  static const double thumb = 30;
}

/// Touch target sizes. Each one starts as millimeters and is converted at
/// 160 logical pixels per inch.
abstract final class LTarget {
  /// 9.2 mm, enough for single taps with a thumb.
  ///
  /// Parhi, Karlson & Bederson (2006), https://doi.org/10.1145/1152215.1152260
  static const double base = 58;

  /// 10.2 mm, for controls that touch the edge of the screen, where taps are
  /// less accurate.
  ///
  /// Hoober (2017), "Design for Fingers, Touch, and People, Part 3".
  static const double edge = 64;

  /// 14 mm, the size that keeps errors low while walking.
  ///
  /// Conradi, Busch & Alexander (2015),
  /// https://doi.org/10.1016/j.promfg.2015.07.182
  static const double walking = 88;

  /// Converts logical pixels to millimeters at 160 logical pixels per inch.
  static double toMillimeters(double logicalPixels) =>
      logicalPixels * 25.4 / 160;

  /// Converts millimeters to logical pixels at 160 logical pixels per inch.
  static double fromMillimeters(double millimeters) => millimeters * 160 / 25.4;
}

/// Time limits for feedback.
abstract final class LTiming {
  /// How long a control takes to return to rest. The pressed state itself
  /// appears without any animation.
  static const Duration release = Duration(milliseconds: 160);

  /// How long menus, sheets and bars take to appear.
  static const Duration enter = Duration(milliseconds: 200);

  /// Limit for visible feedback. Past this a button starts to feel worse.
  ///
  /// Kaaresoja, Brewster & Lantz (2014), https://doi.org/10.1145/2611387
  static const Duration feedback = Duration(milliseconds: 100);

  /// Below this, no progress indicator is shown.
  ///
  /// Nielsen (1993), "Response Times: The 3 Important Limits".
  static const Duration quiet = Duration(seconds: 1);

  /// Above this, progress shows a percentage and a way to cancel.
  ///
  /// Nielsen (1993), "Response Times: The 3 Important Limits".
  static const Duration long = Duration(seconds: 10);

  /// How long undo stays available. A design choice: no study found yet.
  static const Duration undo = Duration(seconds: 8);
}
