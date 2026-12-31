import 'package:flutter/widgets.dart';

// The full name. With TextStyle.package, styles that inherit from this one
// would look for their own font in this package too.
const String _family = 'packages/luwes/Plus Jakarta Sans';

TextStyle _style(
  double size,
  double line,
  FontWeight weight, [
  double tracking = 0,
]) => TextStyle(
  fontFamily: _family,
  fontSize: size,
  height: line / size,
  fontWeight: weight,
  letterSpacing: size * tracking,
  leadingDistribution: TextLeadingDistribution.even,
  decoration: TextDecoration.none,
);

/// The text styles every component reads. None of them carries a color.
@immutable
class LType {
  /// Creates a set of styles, starting from Plus Jakarta Sans.
  LType({
    TextStyle? figure,
    TextStyle? title,
    TextStyle? heading,
    TextStyle? reading,
    TextStyle? body,
    TextStyle? caption,
    TextStyle? label,
    TextStyle? tab,
  }) : figure = figure ?? _style(40, 44, FontWeight.w800, -0.03),
       title = title ?? _style(32, 38, FontWeight.w800, -0.02),
       heading = heading ?? _style(20, 26, FontWeight.w700, -0.01),
       reading = reading ?? _style(18, 29, FontWeight.w400),
       body = body ?? _style(16, 24, FontWeight.w500),
       caption = caption ?? _style(14, 20, FontWeight.w500),
       label = label ?? _style(16, 20, FontWeight.w700),
       tab = tab ?? _style(13, 16, FontWeight.w700);

  /// The same sizes and weights in another font family.
  factory LType.family(String family, {String? package}) {
    TextStyle swap(TextStyle s) => TextStyle(
      fontFamily: package == null ? family : 'packages/$package/$family',
      fontSize: s.fontSize,
      height: s.height,
      fontWeight: s.fontWeight,
      letterSpacing: s.letterSpacing,
      leadingDistribution: s.leadingDistribution,
      decoration: s.decoration,
    );
    final base = LType();
    return LType(
      figure: swap(base.figure),
      title: swap(base.title),
      heading: swap(base.heading),
      reading: swap(base.reading),
      body: swap(base.body),
      caption: swap(base.caption),
      label: swap(base.label),
      tab: swap(base.tab),
    );
  }

  /// The one most important number on a screen. 40 on 44.
  final TextStyle figure;

  /// Screen title. 32 on 38.
  final TextStyle title;

  /// Section and card titles. 20 on 26.
  final TextStyle heading;

  /// Long paragraphs. 18 on 29.
  final TextStyle reading;

  /// Lists and forms. 16 on 24.
  final TextStyle body;

  /// Supporting notes. 14 on 20.
  final TextStyle caption;

  /// Buttons and field labels. 16 on 20.
  final TextStyle label;

  /// Labels under icons. 13 on 16, the smallest size in use.
  final TextStyle tab;

  List<TextStyle> get _all => [
    figure,
    title,
    heading,
    reading,
    body,
    caption,
    label,
    tab,
  ];

  @override
  bool operator ==(Object other) {
    if (other is! LType) return false;
    final a = _all, b = other._all;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(_all);
}
