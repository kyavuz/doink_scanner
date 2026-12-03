import 'package:flutter/material.dart';
import '../../../core/theme/doink_colors.dart';

class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context) => const _EmptyFeatureScreen(
        eyebrow: 'DOINK / COLLECTION',
        title: 'MY COLLECTION',
        message: 'Vehicles and structures you save will appear here.',
        icon: Icons.collections_bookmark_outlined,
      );
}

class _EmptyFeatureScreen extends StatelessWidget {
  const _EmptyFeatureScreen(
      {required this.eyebrow,
      required this.title,
      required this.message,
      required this.icon});
  final String eyebrow, title, message;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(eyebrow,
                style: const TextStyle(
                    color: DoinkColors.accent,
                    fontSize: 10,
                    letterSpacing: 1.8)),
            const SizedBox(height: 10),
            Text(title,
                style: const TextStyle(
                    color: DoinkColors.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.4)),
            const SizedBox(height: 24),
            Icon(icon, size: 54, color: DoinkColors.textSecondary),
            const SizedBox(height: 16),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: DoinkColors.textSecondary, fontSize: 13)),
          ]),
        ),
      );
}
