import 'package:flutter/material.dart';
import '../../../core/theme/doink_colors.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) => const Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.history, size: 52, color: DoinkColors.textSecondary),
          SizedBox(height: 16),
          Text('SCAN HISTORY',
              style: TextStyle(
                  color: DoinkColors.textPrimary,
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.3)),
          SizedBox(height: 8),
          Text('Your recent scans will appear here.',
              style: TextStyle(color: DoinkColors.textSecondary, fontSize: 12)),
        ]),
      );
}
