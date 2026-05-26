import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../editor/presentation/editor_screen.dart';
import '../../editor/providers/editor_providers.dart';
import '../../gallery/presentation/gallery_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: colorScheme.error),
            tooltip: 'Wyloguj się',
            onPressed: () {
              FirebaseAuth.instance.signOut();
            }
          )
        ],
      ),
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24.0),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [colorScheme.primaryContainer, colorScheme.surface],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Pixel Art Maker',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: colorScheme.primary),
            ),
            const SizedBox(height: 48),

            _buildDashboardButton(
              context,
              icon: Icons.add_box_outlined,
              title: 'Nowy Projekt',
              subtitle: 'Zacznij projekt z czystą siatką.',
              color: colorScheme.primary,
              onTap: () {
                _showSizePickerDialog(context, ref);
              },
            ),
            const SizedBox(height: 16),

            _buildDashboardButton(
              context,
              icon: Icons.collections_outlined,
              title: 'Moje Projekty',
              subtitle: 'Zobacz i edytuj swoje projekty',
              color: colorScheme.tertiary,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const GalleryScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showSizePickerDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Wybierz rozmiar siatki'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.grid_on),
                title: const Text('16 x 16 (Klasyczny)'),
                onTap: () => _startNewProject(context, ref, 16),
              ),
              ListTile(
                leading: const Icon(Icons.grid_view),
                title: const Text('32 x 32 (Szczegółowy)'),
                onTap: () => _startNewProject(context, ref, 32),
              ),
              ListTile(
                leading: const Icon(Icons.apps),
                title: const Text('64 x 64 (Pro)'),
                onTap: () => _startNewProject(context, ref, 64),
              ),
            ],
          ),
        );
      }
    );
  }

  void _startNewProject(BuildContext context, WidgetRef ref, int size) {
    ref.read(gridProvider.notifier).initGrid(size);
    Navigator.of(context).pop();
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => EditorScreen()),
    );
  }

  Widget _buildDashboardButton(
    BuildContext context, {
      required IconData icon,
      required String title,
      required String subtitle,
      required Color color,
      required VoidCallback onTap,
    }) {
      final colorScheme = Theme.of(context).colorScheme;
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: colorScheme.shadow.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: Row(
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: TextStyle(fontSize: 14, color: colorScheme.onSurface)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 16, color: colorScheme.outlineVariant),
            ],
          ),
        ),
      );
    }
}