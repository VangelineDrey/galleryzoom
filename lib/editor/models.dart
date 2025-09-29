import 'package:flutter/material.dart';

class Stroke {
  final Color color;
  final double width;
  final List<Offset> points;

  Stroke({
    required this.color,
    required this.width,
    required this.points,
  });
}

class TextAnnotation {
  String text;
  Offset position;
  Color color;
  double size;

  TextAnnotation({
    required this.text,
    required this.position,
    required this.color,
    required this.size,
  });
}

enum ToolMode {
  view,
  draw,
  erase,
  text,
}
