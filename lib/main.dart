import 'package:flutter/material.dart';
import 'editor/editor_page.dart';

void main() {
  runApp(const GalleryApp());
}

class GalleryApp extends StatelessWidget {
  const GalleryApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        title: 'Gallery Zoom & Anotate',
        theme: ThemeData(primarySwatch: Colors.blue),
        home: const EditorPage(),
    );
  }
}
