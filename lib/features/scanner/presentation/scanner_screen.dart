import 'package:flutter/material.dart';

import '../../../core/theme/doink_colors.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  bool _isScanning = false;

  void _simulateScan() async {
    setState(() => _isScanning = true);
    await Future<void>.delayed(const Duration(milliseconds: 1600));
    if (!mounted) return;
    setState(() => _isScanning = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Camera integration is planned for v0.2.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('DOINK / SCANNER',
              style: TextStyle(
                  color: DoinkColors.accent,
                  fontSize: 11,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          const Text('VEHICLE ACQUISITION',
              style: TextStyle(
                  color: DoinkColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1)),
          const SizedBox(height: 18),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF101717),
                border: Border.all(color: DoinkColors.line),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(Icons.directions_car_filled_outlined,
                      size: 112, color: Color(0xFF34413D)),
                  CustomPaint(
                      size: Size.infinite, painter: _ScannerFramePainter()),
                  if (_isScanning)
                    const Positioned(
                      left: 18,
                      right: 18,
                      top: 20,
                      child: LinearProgressIndicator(
                        minHeight: 2,
                        backgroundColor: DoinkColors.line,
                        valueColor: AlwaysStoppedAnimation(DoinkColors.accent),
                      ),
                    ),
                  Positioned(
                    left: 14,
                    top: 14,
                    child: Text(
                        _isScanning
                            ? 'ANALYZING IMAGE...'
                            : 'CAMERA FEED // STANDBY',
                        style: const TextStyle(
                            color: DoinkColors.accent,
                            fontSize: 9,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w700)),
                  ),
                  const Positioned(
                    left: 14,
                    bottom: 14,
                    child: Text('SIMULATION MODE · V1.0.0',
                        style: TextStyle(
                            color: DoinkColors.textSecondary,
                            fontSize: 9,
                            letterSpacing: 1)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
              'Keep the entire vehicle in frame. Use a clear front or rear angle.',
              style: TextStyle(
                  color: DoinkColors.textSecondary, fontSize: 12, height: 1.5)),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton.icon(
              onPressed: _isScanning ? null : _simulateScan,
              icon: Icon(_isScanning
                  ? Icons.hourglass_top
                  : Icons.center_focus_strong),
              label: Text(_isScanning ? 'ANALYZING' : 'CAPTURE VEHICLE'),
              style: FilledButton.styleFrom(
                backgroundColor: DoinkColors.accent,
                foregroundColor: DoinkColors.background,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6)),
                textStyle: const TextStyle(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                    fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScannerFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = DoinkColors.accent.withValues(alpha: .8)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    const corner = 24.0;
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: size.width * .72,
      height: size.height * .52,
    );
    final path = Path()
      ..moveTo(rect.left, rect.top + corner)
      ..lineTo(rect.left, rect.top)
      ..lineTo(rect.left + corner, rect.top)
      ..moveTo(rect.right - corner, rect.top)
      ..lineTo(rect.right, rect.top)
      ..lineTo(rect.right, rect.top + corner)
      ..moveTo(rect.right, rect.bottom - corner)
      ..lineTo(rect.right, rect.bottom)
      ..lineTo(rect.right - corner, rect.bottom)
      ..moveTo(rect.left + corner, rect.bottom)
      ..lineTo(rect.left, rect.bottom)
      ..lineTo(rect.left, rect.bottom - corner);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
