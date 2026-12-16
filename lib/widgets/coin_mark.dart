import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Flat coin-and-sprout mark used by Iponna, drawn from the brand SVG.
class CoinMark extends StatelessWidget {
  const CoinMark({super.key, this.size = 24, this.color = AppColors.accent});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _CoinMarkPainter(color),
    );
  }
}

class _CoinMarkPainter extends CustomPainter {
  const _CoinMarkPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2 * s
      ..strokeJoin = StrokeJoin.round;

    canvas.drawCircle(Offset(12 * s, 12 * s), 8.5 * s, stroke);
    canvas.drawLine(
      Offset(12 * s, 16.5 * s),
      Offset(12 * s, 11.5 * s),
      stroke..strokeCap = StrokeCap.round,
    );

    final leftLeaf = Path()
      ..moveTo(12 * s, 12.5 * s)
      ..cubicTo(9.5 * s, 12.5 * s, 8 * s, 11 * s, 8 * s, 8.5 * s)
      ..cubicTo(10.5 * s, 8.5 * s, 12 * s, 10 * s, 12 * s, 12.5 * s)
      ..close();
    canvas.drawPath(leftLeaf, stroke);

    final rightLeaf = Path()
      ..moveTo(12 * s, 10.5 * s)
      ..cubicTo(12 * s, 8 * s, 13.5 * s, 6.5 * s, 16 * s, 6.5 * s)
      ..cubicTo(16 * s, 9 * s, 14.5 * s, 10.5 * s, 12 * s, 10.5 * s)
      ..close();
    canvas.drawPath(rightLeaf, stroke);
  }

  @override
  bool shouldRepaint(_CoinMarkPainter oldDelegate) => oldDelegate.color != color;
}
