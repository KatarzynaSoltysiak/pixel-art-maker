import 'package:flutter/material.dart';

class PixelPainter extends CustomPainter {
  final List<Color> pixels;
  final int gridSize;

  PixelPainter(this.pixels, this.gridSize);

  @override
  void paint(Canvas canvas, Size size) {
    final double pixelSize = size.width / gridSize;

    for (int i = 0; i< pixels.length; i++) {
      final int x = i % gridSize;
      final int y = i ~/ gridSize;

      final Rect rect = Rect.fromLTWH(
        x * pixelSize,
        y * pixelSize,
        pixelSize,
        pixelSize,
      );

      final Paint paint = Paint()..color = pixels[i];
      canvas.drawRect(rect, paint);

      final Paint gridPaint = Paint()
        ..color = Colors.grey.withOpacity(0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5;
      canvas.drawRect(rect, gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant PixelPainter oldDelegate) {
    return oldDelegate.pixels != pixels;
  }
}