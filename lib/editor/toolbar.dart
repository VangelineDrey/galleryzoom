import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'models.dart';

class ToolBar extends StatelessWidget {
  final ToolMode currentMode;
  final Color selectedColor;
  final double strokeWidth;
  final ValueChanged<ToolMode> onModeChange;
  final ValueChanged<Color> onColorChange;
  final ValueChanged<double> onStrokeWidthChange;
  final VoidCallback onAddText;
  final VoidCallback onDeleteText;

  const ToolBar({
    super.key,
    required this.currentMode,
    required this.selectedColor,
    required this.strokeWidth,
    required this.onModeChange,
    required this.onColorChange,
    required this.onStrokeWidthChange,
    required this.onAddText,
    required this.onDeleteText,
  });

  void _showColorPicker(BuildContext context) {
    Color tempColor = selectedColor;

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text("Pilih Warna"),
          content: SingleChildScrollView(
            child: ColorPicker(
              pickerColor: tempColor,
              onColorChanged: (color) {
                tempColor = color;
              },
              enableAlpha: false,
              pickerAreaHeightPercent: 0.8,
            ),
          ),
          actions: [
            TextButton(
              child: const Text("Batal"),
              onPressed: () => Navigator.of(ctx).pop(),
            ),
            ElevatedButton(
              child: const Text("OK"),
              onPressed: () {
                onColorChange(tempColor);
                Navigator.of(ctx).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey[200],
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: Icon(Icons.remove_red_eye,
                    color: currentMode == ToolMode.view ? Colors.blue : Colors.black),
                onPressed: () => onModeChange(ToolMode.view),
              ),
              IconButton(
                icon: Icon(Icons.brush,
                    color: currentMode == ToolMode.draw ? Colors.blue : Colors.black),
                onPressed: () => onModeChange(ToolMode.draw),
              ),
              IconButton(
                icon: Icon(Icons.clear,
                    color: currentMode == ToolMode.erase ? Colors.blue : Colors.black),
                onPressed: () => onModeChange(ToolMode.erase),
              ),
              IconButton(
                icon: Icon(Icons.palette, color: selectedColor),
                onPressed: () => _showColorPicker(context),
              ),
              IconButton(
                icon: const Icon(Icons.text_fields),
                onPressed: onAddText,
              ),
              IconButton(
                icon: const Icon(Icons.delete),
                color: Colors.red,
                onPressed: onDeleteText,
              ),
            ],
          ),
          if (currentMode == ToolMode.draw)
            Slider(
              value: strokeWidth,
              min: 1,
              max: 10,
              activeColor: selectedColor,
              onChanged: onStrokeWidthChange,
            ),
        ],
      ),
    );
  }
}
