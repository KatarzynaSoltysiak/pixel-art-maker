import 'dart:typed_data';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:screenshot/screenshot.dart';
import 'package:gal/gal.dart';
import '../providers/editor_providers.dart';
import 'pixel_painter.dart';
import '../../../core/database_helper.dart';

class EditorScreen extends ConsumerWidget {
  EditorScreen({super.key});

  final ScreenshotController screenshotController = ScreenshotController();

  static const List<Color> _paletteColors = [
    Colors.black,
    Colors.red,
    Colors.green,
    Colors.blue,
    Colors.yellow,
    Colors.orange,
    Colors.purple,
    Colors.pink,
    Colors.brown,
    Colors.grey,
    Colors.white,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pixels = ref.watch(gridProvider);
    final selectedColor = ref.watch(selectedColorProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final int dynamicGridSize = sqrt(pixels.length).toInt();
    final isDrawingMode = ref.watch(isDrawingModeProvider);

    return Scaffold(
      appBar: AppBar(
        title:  Text('Edytor ($dynamicGridSize x $dynamicGridSize)'),
        actions: [
          IconButton(
            icon: Icon(isDrawingMode ? Icons.pan_tool : Icons.edit),
            tooltip: isDrawingMode ? 'Włącz tryb przesuwania płótna' : 'Włącz tryb rysowania',
            onPressed: () {
              ref.read(isDrawingModeProvider.notifier).toggle();
            },
          ),
          IconButton(
            icon: const Icon(Icons.sd_storage),
            tooltip: 'Zapisz projekt w aplikacji',
            onPressed: () async {
              final currentPixels = ref.read(gridProvider);
              final projectName = 'Projekt ${DateTime.now().hour}:${DateTime.now().minute}';
              await DatabaseHelper.instance.saveProject(projectName, currentPixels);

              ref.invalidate(savedProjectsProvider);

              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Zapisano w bazie jako $projectName'),
                    backgroundColor: colorScheme.primary,
                  ),
                );
              }
            }
          ),
          IconButton(
            icon: const Icon(Icons.save_alt),
            tooltip: 'Zapisz do galerii',
            onPressed: () => _exportImage(context),
          ),
          IconButton(
            icon: Icon(Icons.delete_outline, color: colorScheme.error),
            tooltip: 'Wyczyść siatkę',
            onPressed: () {
              ref.read(gridProvider.notifier).clearGrid();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
            color: colorScheme.surfaceContainer,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 8.0, bottom: 8.0),
                  child: Text(
                    'Paleta kolorów',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                SizedBox(
                  height: 50,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _paletteColors.length + 1,
                    itemBuilder: (context, index) {
                      if (index == _paletteColors.length) {
                        return GestureDetector(
                          onTap: () => _showColorPickerDialog(context, ref),
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 6.0),
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: colorScheme.surfaceContainerHigh,
                              shape: BoxShape.circle,
                              border: Border.all(color: colorScheme.outline),
                            ),
                            child: Icon(Icons.add, color: colorScheme.onSurfaceVariant),
                          ),
                        );
                      }
                      final color = _paletteColors[index];
                      final isSelected = color == selectedColor;

                      return GestureDetector(
                        onTap: () {
                          ref.read(selectedColorProvider.notifier).setColor(color);
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 6.0),
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected ? colorScheme.primary : colorScheme.outlineVariant,
                              width: isSelected ? 4.0 : 1.0,
                            ),
                            boxShadow: isSelected
                              ? [BoxShadow(color: colorScheme.primary.withOpacity(0.4), blurRadius: 6)]
                              : null,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final double canvasSize = constraints.maxWidth;
                      return ClipRect(
                        child: InteractiveViewer(
                          panEnabled: !isDrawingMode,
                          minScale: 1.0,
                          maxScale: 15.0,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onPanUpdate: isDrawingMode ? (details) => _updatePixel(details.localPosition, ref, canvasSize, dynamicGridSize) : null,
                            onTapDown: isDrawingMode ? (details) => _updatePixel(details.localPosition, ref, canvasSize, dynamicGridSize) : null,
                            child: Screenshot(
                              controller: screenshotController,
                              child: CustomPaint(
                                size: Size(canvasSize, canvasSize),
                                painter: PixelPainter(pixels, dynamicGridSize),
                              ),
                            ),
                          ),
                        ),
                      );                     
                    }
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _updatePixel(Offset localPosition, WidgetRef ref, double canvasSize, int dynamicGridSize) {
    final double pixelSize = canvasSize / dynamicGridSize;

    final int x = (localPosition.dx / pixelSize).floor();
    final int y = (localPosition.dy / pixelSize).floor();

    if (x >= 0 && x < dynamicGridSize && y >= 0 && y < dynamicGridSize) {
      final int index = y * dynamicGridSize + x;
      final color = ref.read(selectedColorProvider);
      ref.read(gridProvider.notifier).updatePixel(index, color);
    }
  }

  Future<void> _exportImage(BuildContext context) async {
    final colorScheme = Theme.of(context).colorScheme;
    try {
      final Uint8List? imageBytes = await screenshotController.capture();

      if (imageBytes != null) {
        final hasAccess = await Gal.hasAccess();
        if (!hasAccess) {
          await Gal.requestAccess();
        }

        await Gal.putImageBytes(
          imageBytes, 
          name: "pixel_art_${DateTime.now().millisecondsSinceEpoch}",
          album: "Pixel_Art_Maker"
        );

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Zapisano w galerii.'),
              backgroundColor: colorScheme.primary,
            ),
          );
        }
      }
    } on GalException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Błąd zapisu: ${e.type.message}'),
            backgroundColor: colorScheme.error,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Nieoczekiwany błąd: $e'),
            backgroundColor: colorScheme.error,
          ),
        );
      }
    }
  }

  void _showColorPickerDialog(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    double r = 0;
    double g = 0;
    double b = 0;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            final currentColor = Color.fromARGB(255, r.toInt(), g.toInt(), b.toInt());

            return AlertDialog(
              title: const Text('Wybierz własny kolor'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: double.infinity,
                    height: 60,
                    decoration: BoxDecoration(
                      color: currentColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: colorScheme.outline),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Text('R: ', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                      Expanded(
                        child: Slider(
                          value: r,
                          min: 0,
                          max: 255,
                          activeColor: Colors.red,
                          onChanged: (value) => setState(() => r = value),
                        ),
                      ),
                      Text(r.toInt().toString()),
                    ],
                  ),
                  Row(
                    children: [
                      const Text('G: ', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                      Expanded(
                        child: Slider(
                          value: g,
                          min: 0,
                          max: 255,
                          activeColor: Colors.green,
                          onChanged: (value) => setState(() => g = value),
                        ),
                      ),
                      Text(g.toInt().toString()),
                    ],
                  ),
                  Row(
                    children: [
                      const Text('B: ', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                      Expanded(
                        child: Slider(
                          value: b,
                          min: 0,
                          max: 255,
                          activeColor: Colors.blue,
                          onChanged: (value) => setState(() => b = value),
                        ),
                      ),
                      Text(b.toInt().toString()),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(), 
                  child: const Text('Anuluj'),
                ),
                ElevatedButton(
                  onPressed: () {
                    ref.read(selectedColorProvider.notifier).setColor(currentColor);
                    Navigator.of(context).pop();
                  },
                  child: const Text('Wybierz'),
                ),
              ],
            ); 
          },
        );
      },
    );
  }
}