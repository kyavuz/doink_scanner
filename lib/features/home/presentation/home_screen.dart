import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/doink_colors.dart';
import '../../../shared/widgets/section_label.dart';
import '../../../shared/widgets/status_chip.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        const Row(
          children: [
            Text('DOINK',
                style: TextStyle(
                  color: DoinkColors.accent,
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 3.5,
                )),
            Spacer(),
            StatusChip(label: 'SYSTEM ONLINE'),
          ],
        ),
        const SizedBox(height: 34),
        const Text('VEHICLE INTELLIGENCE',
            style: TextStyle(
              color: DoinkColors.textSecondary,
              fontSize: 10,
              letterSpacing: 2.2,
              fontWeight: FontWeight.w700,
            )),
        const SizedBox(height: 8),
        Text('Know what\nyou are looking at.',
            style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 26),
        _ScanPanel(onTap: () => context.go('/scanner')),
        const SizedBox(height: 30),
        const SectionLabel(title: 'OVERVIEW', trailing: 'LOCAL DEVICE'),
        const SizedBox(height: 12),
        const Row(
          children: [
            Expanded(child: _MetricCard(value: '00', label: 'SAVED VEHICLES')),
            SizedBox(width: 10),
            Expanded(child: _MetricCard(value: '00', label: 'TOTAL SCANS')),
          ],
        ),
        const SizedBox(height: 28),
        const SectionLabel(title: 'RECENT ACTIVITY', trailing: 'LATEST'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: DoinkColors.surface,
            border: Border.all(color: DoinkColors.line),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Row(
            children: [
              Icon(Icons.radar, color: DoinkColors.textSecondary, size: 22),
              SizedBox(width: 12),
              Expanded(
                  child: Text('No scans recorded yet.',
                      style: TextStyle(
                          color: DoinkColors.textSecondary, fontSize: 13))),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text('DOINK // VEHICLE RECOGNITION INTERFACE',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: DoinkColors.textSecondary,
                fontSize: 9,
                letterSpacing: 1.2)),
      ],
    );
  }
}

class _ScanPanel extends StatelessWidget {
  const _ScanPanel({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 190,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: DoinkColors.surfaceRaised,
          borderRadius: BorderRadius.circular(8),
          border:
              Border.all(color: DoinkColors.accentMuted.withValues(alpha: .65)),
        ),
        child: Stack(
          children: [
            Positioned(
                right: 0,
                top: 0,
                child: Icon(Icons.center_focus_weak,
                    size: 78,
                    color: DoinkColors.accent.withValues(alpha: .18))),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('01 / IDENTIFICATION',
                    style: TextStyle(
                        color: DoinkColors.accent,
                        fontSize: 10,
                        letterSpacing: 1.7,
                        fontWeight: FontWeight.w700)),
                Spacer(),
                Text('START VEHICLE SCAN',
                    style: TextStyle(
                        color: DoinkColors.textPrimary,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1)),
                SizedBox(height: 6),
                Text('Capture a vehicle to identify its make and model.',
                    style: TextStyle(
                        color: DoinkColors.textSecondary, fontSize: 11)),
                SizedBox(height: 16),
                Row(children: [
                  Text('INITIALIZE SCANNER',
                      style: TextStyle(
                          color: DoinkColors.accent,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4)),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward,
                      color: DoinkColors.accent, size: 15),
                ]),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: DoinkColors.surface,
          border: Border.all(color: DoinkColors.line),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value,
              style: const TextStyle(
                  color: DoinkColors.textPrimary,
                  fontSize: 27,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          Text(label,
              style: const TextStyle(
                  color: DoinkColors.textSecondary,
                  fontSize: 9,
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w700)),
        ]),
      );
}
