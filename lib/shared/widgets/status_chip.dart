import 'package:flutter/material.dart';
import '../../core/theme/doink_colors.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: DoinkColors.accentMuted),
          borderRadius: BorderRadius.circular(3),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                  color: DoinkColors.accent, shape: BoxShape.circle)),
          const SizedBox(width: 7),
          Text(label,
              style: const TextStyle(
                  color: DoinkColors.accent,
                  fontSize: 8,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w800)),
        ]),
      );
}
