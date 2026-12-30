import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luwes/luwes.dart';

void main() {
  test('targets match the millimeters in the studies', () {
    expect(LTarget.toMillimeters(LTarget.base), greaterThanOrEqualTo(9.2));
    expect(LTarget.toMillimeters(LTarget.edge), inInclusiveRange(10, 10.5));
    expect(LTarget.toMillimeters(LTarget.walking), closeTo(14, 0.05));
    expect(LTarget.fromMillimeters(25.4), 160);
  });

  test('no text style goes below 13', () {
    final type = LType();
    for (final style in [
      type.figure,
      type.title,
      type.heading,
      type.reading,
      type.body,
      type.caption,
      type.label,
      type.tab,
    ]) {
      expect(style.fontSize, greaterThanOrEqualTo(13));
      expect(style.fontFamily, 'packages/luwes/Plus Jakarta Sans');
    }
  });

  test('another font family keeps the sizes and weights', () {
    final type = LType.family('Atkinson');
    expect(type.title.fontFamily, 'Atkinson');
    expect(type.title.fontSize, LType().title.fontSize);
    expect(type.label.fontWeight, FontWeight.w700);
    expect(type, LType.family('Atkinson'));
    expect(type, isNot(LType()));
  });
}
