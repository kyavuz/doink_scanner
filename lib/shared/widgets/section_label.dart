import 'package:flutter/material.dart';
import '../../core/theme/doink_colors.dart';

class SectionLabel extends StatelessWidget {
  const SectionLabel({super.key, required this.title, this.trailing});
  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) => Row(children: [
        Text(title,
            style: const TextStyle(
                color: DoinkColors.textPrimary,
                fontSize: 10,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w800)),
        const Spacer(),
        if (trailing != null)
          Text(trailing!,
              style: const TextStyle(
                  color: DoinkColors.textSecondary,
                  fontSize: 9,
                  letterSpacing: 1)),
      ]);
}
