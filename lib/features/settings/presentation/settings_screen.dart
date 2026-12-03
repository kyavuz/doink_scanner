import 'package:flutter/material.dart';
import '../../../core/theme/doink_colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          Text('DOINK / PREFERENCES',
              style: TextStyle(
                  color: DoinkColors.accent,
                  fontSize: 10,
                  letterSpacing: 1.8,
                  fontWeight: FontWeight.w700)),
          SizedBox(height: 10),
          Text('SETTINGS',
              style: TextStyle(
                  color: DoinkColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2)),
          SizedBox(height: 24),
          _SettingRow(title: 'Language', value: 'English'),
          _SettingRow(title: 'Appearance', value: 'Dark'),
          _SettingRow(title: 'Version', value: '0.1.0'),
          _SettingRow(title: 'Data & privacy', value: 'Local prototype'),
        ],
      );
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({required this.title, required this.value});
  final String title, value;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 17),
        decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: DoinkColors.line))),
        child: Row(children: [
          Expanded(
              child: Text(title,
                  style: const TextStyle(
                      color: DoinkColors.textPrimary, fontSize: 13))),
          Text(value,
              style: const TextStyle(
                  color: DoinkColors.textSecondary, fontSize: 12)),
        ]),
      );
}
