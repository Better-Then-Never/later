import 'package:flutter/material.dart';

/// The bin of "Delete", in the icons' rounded stroke.
class TrashMark extends StatelessWidget {
  const TrashMark({super.key, required this.color, this.size = 24});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _TrashPainter(color)),
  );
}

class _TrashPainter extends CustomPainter {
  const _TrashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on a 24 dp grid.
    canvas.scale(size.width / 24);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      // The lid and its handle.
      ..drawLine(const Offset(4, 6.5), const Offset(20, 6.5), paint)
      ..drawPath(
        Path()
          ..moveTo(9, 6.5)
          ..lineTo(9, 4.2)
          ..quadraticBezierTo(9, 3, 10.2, 3)
          ..lineTo(13.8, 3)
          ..quadraticBezierTo(15, 3, 15, 4.2)
          ..lineTo(15, 6.5),
        paint,
      )
      // The can.
      ..drawPath(
        Path()
          ..moveTo(6, 6.5)
          ..lineTo(6.7, 19)
          ..quadraticBezierTo(6.8, 21, 8.8, 21)
          ..lineTo(15.2, 21)
          ..quadraticBezierTo(17.2, 21, 17.3, 19)
          ..lineTo(18, 6.5),
        paint,
      )
      ..drawLine(const Offset(10, 10.5), const Offset(10, 17), paint)
      ..drawLine(const Offset(14, 10.5), const Offset(14, 17), paint);
  }

  @override
  bool shouldRepaint(_TrashPainter old) => old.color != color;
}
