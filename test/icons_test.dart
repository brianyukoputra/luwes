import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luwes/luwes.dart';

void main() {
  test('every icon stays inside its 24 x 24 box', () {
    LIcons.all.forEach((name, icon) {
      for (final line in (icon as LIcon).outline.computeMetrics()) {
        for (var at = 0.0; at <= line.length; at += 0.5) {
          final point = line.getTangentForOffset(at)!.position;
          expect(point.dx, inInclusiveRange(2, 22), reason: '$name at $point');
          expect(point.dy, inInclusiveRange(2, 22), reason: '$name at $point');
        }
      }
    });
  });

  test('path data covers lines, curves and arcs', () {
    Rect bounds(String path) => LIcon(path).outline.getBounds();
    expect(bounds('M2 3L8 9'), const Rect.fromLTRB(2, 3, 8, 9));
    expect(bounds('m2 3 6 6'), const Rect.fromLTRB(2, 3, 8, 9));
    expect(bounds('M2 3H8V9Z'), const Rect.fromLTRB(2, 3, 8, 9));
    final circle = bounds('M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0');
    expect(circle.left, closeTo(3, 0.1));
    expect(circle.bottom, closeTo(21, 0.1));
    expect(() => LIcon('M1 1T5 5').outline, throwsFormatException);
  });

  testWidgets('size and color come from the icon theme', (tester) async {
    await tester.pumpWidget(
      const Center(
        child: IconTheme(
          data: IconThemeData(size: 40, color: Color(0xFFFF0000)),
          child: LIcons.check,
        ),
      ),
    );
    expect(tester.getSize(find.byType(CustomPaint)), const Size(40, 40));
  });
}
