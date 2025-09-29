import 'package:flutter/material.dart';
import 'models.dart';

class ImagePainter extends CustomPainter {
  final List<Stroke> strokes;
  final Stroke? currentStroke;
  final List<TextAnnotation> texts;
  final TextAnnotation? selectedText;

  ImagePainter({
    required this.strokes,
    required this.currentStroke,
    required this.texts,
    required this.selectedText,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (final stroke in strokes) {
      paint.color = stroke.color;
      paint.strokeWidth = stroke.width;
      for (int i = 0; i < stroke.points.length - 1; i++) {
        canvas.drawLine(stroke.points[i], stroke.points[i + 1], paint);
      }
    }

    if (currentStroke != null) {
      paint.color = currentStroke!.color;
      paint.strokeWidth = currentStroke!.width;
      for (int i = 0; i < currentStroke!.points.length - 1; i++) {
        canvas.drawLine(currentStroke!.points[i], currentStroke!.points[i + 1], paint);
      }
    }

    for (final text in texts) {
      final tp = TextPainter(
        text: TextSpan(
          text: text.text,
          style: TextStyle(color: text.color, fontSize: text.size),
        ),
        textDirection: TextDirection.ltr,
      );
      tp.layout();
      tp.paint(canvas, text.position);

      if (text == selectedText) {
        final rect = text.position & tp.size;
        final borderPaint = Paint()
          ..color = Colors.blue
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;
        canvas.drawRect(rect, borderPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant ImagePainter oldDelegate) {
    return true;
  }
}
