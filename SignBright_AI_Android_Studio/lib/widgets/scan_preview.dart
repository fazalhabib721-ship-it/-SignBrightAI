// Draws the illustrative frame for the UI-only fallback screen.

import 'package:flutter/material.dart';

class ScanPreview extends StatelessWidget {
  const ScanPreview({
    super.key,
    required this.backgroundColor,
    required this.frameColor,
    this.aspectRatio = 1.28,
  });

  final Color backgroundColor;
  final Color frameColor;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _ScanFramePainter(frameColor)),
            ),
            Icon(Icons.back_hand_outlined, size: 45, color: frameColor),
          ],
        ),
      ),
    );
  }
}

class _ScanFramePainter extends CustomPainter {
  const _ScanFramePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()..color = color.withAlpha(24);
    for (double x = 22; x < size.width; x += 22) {
      for (double y = 22; y < size.height; y += 22) {
        canvas.drawCircle(Offset(x, y), 1, grid);
      }
    }

    final center = size.center(Offset.zero);
    final frame = Rect.fromCenter(
      center: center,
      width: size.width * .48,
      height: size.height * .70,
    );
    final stroke = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    const length = 12.0;
    final corners = [
      (frame.topLeft, 1.0, 1.0),
      (frame.topRight, -1.0, 1.0),
      (frame.bottomLeft, 1.0, -1.0),
      (frame.bottomRight, -1.0, -1.0),
    ];
    for (final (corner, x, y) in corners) {
      canvas.drawLine(corner, corner + Offset(x * length, 0), stroke);
      canvas.drawLine(corner, corner + Offset(0, y * length), stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _ScanFramePainter oldDelegate) {
    return color != oldDelegate.color;
  }
}
