import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pixel_app/core/database_helper.dart';

class SelectedColorNotifier extends Notifier<Color> {
  @override
  Color build() {
    return Colors.black;
  }

  void setColor(Color newColor) {
    state = newColor;
  }
}  

final selectedColorProvider = NotifierProvider<SelectedColorNotifier, Color>(SelectedColorNotifier.new);

class GridNotifier extends Notifier<List<Color>> {
  @override
  List<Color> build() {
    return List.generate(16 * 16, (_) => Colors.white);
  }

  void initGrid(int size) {
    state = List.generate(size * size, (_) => Colors.white);
  }

  void updatePixel(int index, Color color) {
    if (index < 0 || index >= state.length) return;

    state = [...state]..[index] = color;
  }

  void clearGrid() {
    state = List.generate(state.length, (_) => Colors.white);
  }

  void loadProject(List<Color> newPixels) {
    state = newPixels;
  }
}

final gridProvider = NotifierProvider<GridNotifier, List<Color>>(GridNotifier.new);

final savedProjectsProvider = FutureProvider.autoDispose<List<Map<String,dynamic>>>((ref) async {
  return await DatabaseHelper.instance.getAllProjects();
});

class DrawingModeNotifier extends Notifier<bool> {
  @override
  bool build() {
    return true;
  }
  void toggle() {
    state = !state;
  }
}

final isDrawingModeProvider = NotifierProvider<DrawingModeNotifier, bool>(DrawingModeNotifier.new);