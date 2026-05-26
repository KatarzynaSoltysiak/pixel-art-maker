import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database_helper.dart';
import '../../editor/presentation/editor_screen.dart';
import '../../editor/presentation/pixel_painter.dart';
import '../../editor/providers/editor_providers.dart';

class GalleryScreen extends ConsumerWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectsAsync = ref.watch(savedProjectsProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Moja Galeria')),
      body: projectsAsync.when(
        data: (projects) {
          if (projects.isEmpty) {
            return const Center(
              child: Text('Brak zapisanych projektów.\nWróć do menu i stwórz coś nowego!'),
            );
          }
          
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: projects.length,
            itemBuilder: (context, index) {
              final project = projects[index];
              final String name = project['name'];
              final String colorsString = project['colors'];
              
              final List<Color> projectPixels = DatabaseHelper.instance.decodeColors(colorsString);

              final int calculatedGridSize = sqrt(projectPixels.length).toInt();

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      border: Border.all(color: colorScheme.outlineVariant),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: CustomPaint(
                      size: const Size(50, 50),
                      painter: PixelPainter(projectPixels, calculatedGridSize),
                    ),
                  ),
                  title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  subtitle: Text('Siatka: $calculatedGridSize x $calculatedGridSize'),
                  trailing: Icon(Icons.edit_note, color: colorScheme.primary),
                  onTap: () {
                    ref.read(gridProvider.notifier).loadProject(projectPixels);
                    
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => EditorScreen()),
                    );
                  },
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Błąd pobierania galerii: $err')),
      ),
    );
  }
}