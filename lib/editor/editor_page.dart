import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import 'painter.dart';
import 'models.dart';
import 'toolbar.dart';

class EditorPage extends StatefulWidget {
  const EditorPage({super.key});

  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  List<Stroke> strokes = [];
  List<TextAnnotation> texts = [];

  Stroke? currentStroke;
  ToolMode mode = ToolMode.view;
  Color selectedColor = Colors.red;
  double strokeWidth = 4.0;
  TextAnnotation? selectedText;
  XFile? _pickedImage;

  final GlobalKey repaintKey = GlobalKey();

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _pickedImage = image;
      });
    }
  }

  Future<void> _saveImage() async {
    await Permission.storage.request();
    try {
      RenderRepaintBoundary boundary =
      repaintKey.currentContext!.findRenderObject()
      as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData =
      await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData != null) {
        final result = await ImageGallerySaver.saveImage(
          Uint8List.fromList(byteData.buffer.asUint8List()),
          quality: 100,
          name: "annotated_${DateTime.now().millisecondsSinceEpoch}",
        );

        debugPrint("Image saved: $result");

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Image berhasil disimpan ke Gallery")),
          );
        }
      }
    } catch (e) {
      debugPrint("Error saving image: $e");
    }
  }

  void _startStroke(Offset position) {
    if (mode == ToolMode.draw) {
      currentStroke = Stroke(
        color: selectedColor,
        width: strokeWidth,
        points: [position],
      );
    }
  }

  void _updateStroke(Offset position) {
    if (mode == ToolMode.draw && currentStroke != null) {
      setState(() {
        currentStroke!.points.add(position);
      });
    } else if (mode == ToolMode.erase) {
      setState(() {
        strokes.removeWhere(
              (stroke) => stroke.points.any((p) => (p - position).distance < 25),
        );
      });
    }
  }

  void _endStroke() {
    if (currentStroke != null) {
      setState(() {
        strokes.add(currentStroke!);
        currentStroke = null;
      });
    }
  }

  void _addText() async {
    TextEditingController controller = TextEditingController();

    String? result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Tambah Teks"),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: "Masukkan teks..."),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal"),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: const Text("OK"),
            ),
          ],
        );
      },
    );

    if (result != null && result.isNotEmpty) {
      setState(() {
        texts.add(
          TextAnnotation(
            text: result,
            position: const Offset(100, 100),
            color: selectedColor,
            size: 20,
          ),
        );
      });
    }
  }

  void _selectText(Offset position) {
    for (final text in texts.reversed) {
      final tp = TextPainter(
        text: TextSpan(
          text: text.text,
          style: TextStyle(color: text.color, fontSize: text.size),
        ),
        textDirection: TextDirection.ltr,
      );
      tp.layout();
      final rect = text.position & tp.size;

      if (rect.contains(position)) {
        setState(() {
          selectedText = text;
        });
        return;
      }
    }
    setState(() {
      selectedText = null;
    });
  }

  void _moveSelectedText(Offset delta) {
    if (selectedText != null) {
      setState(() {
        selectedText!.position += delta;
      });
    }
  }

  void _deleteSelectedText() {
    if (selectedText != null) {
      setState(() {
        texts.remove(selectedText);
        selectedText = null;
      });
    }
  }

  final TransformationController _transformationController = TransformationController();

  void _handleDoubleTap() {
    final matrix = _transformationController.value;
    final currentScale = matrix.getMaxScaleOnAxis();
    final newScale = currentScale == 1.0 ? 2.0 : 1.0;

    _transformationController.value = Matrix4.identity()..scale(newScale);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Image Annotator"),
        actions: [
          IconButton(
            icon: const Icon(Icons.photo_library),
            onPressed: _pickImage,
          ),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveImage,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: RepaintBoundary(
              key: repaintKey,
              child: GestureDetector(
                onDoubleTap: _handleDoubleTap,
                child: InteractiveViewer(
                  transformationController: _transformationController,
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTapDown: (details) {
                      if (mode == ToolMode.text) {
                        _selectText(details.localPosition);
                      }
                    },
                    onPanStart: (details) {
                      if (mode == ToolMode.draw) {
                        _startStroke(details.localPosition);
                      }
                    },
                    onPanUpdate: (details) {
                      if (mode == ToolMode.text && selectedText != null) {
                        _moveSelectedText(details.delta);
                      } else if (mode == ToolMode.draw || mode == ToolMode.erase) {
                        _updateStroke(details.localPosition);
                      }
                    },
                    onPanEnd: (_) {
                      if (mode == ToolMode.draw) _endStroke();
                    },
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: _pickedImage == null
                              ? Image.asset("images/sample.jpg")
                              : Image.file(File(_pickedImage!.path)),
                        ),
                        Positioned.fill(
                          child: CustomPaint(
                            painter: ImagePainter(
                              strokes: strokes,
                              currentStroke: currentStroke,
                              texts: texts,
                              selectedText: selectedText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          ToolBar(
            currentMode: mode,
            selectedColor: selectedColor,
            strokeWidth: strokeWidth,
            onModeChange: (m) => setState(() => mode = m),
            onColorChange: (c) => setState(() => selectedColor = c),
            onStrokeWidthChange: (w) => setState(() => strokeWidth = w),
            onAddText: _addText,
            onDeleteText: _deleteSelectedText,
          ),
        ],
      ),
    );
  }
}
