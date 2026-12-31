import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Custom vector-painted JobShield emblem used across splash, onboarding, and navigation.
class JobShieldLogo extends StatelessWidget {
  const JobShieldLogo({
    super.key,
    this.size = 96,
    this.showShadow = true,
  });

  final double size;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.28;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1E3A8A),
            Color(0xFF2563EB),
            AppColors.brandSecondary,
          ],
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.28),
          width: size >= 64 ? 1.8 : 1.2,
        ),
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: const Color(0xFF0D9488).withValues(alpha: 0.35),
                  blurRadius: size * 0.32,
                  spreadRadius: size * 0.02,
                  offset: Offset(0, size * 0.08),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.24),
                  blurRadius: size * 0.24,
                  offset: Offset(0, size * 0.1),
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        painter: const _ShieldEmblemPainter(),
      ),
    );
  }
}

class _ShieldEmblemPainter extends CustomPainter {
  const _ShieldEmblemPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final shieldPath = Path()
      ..moveTo(w * 0.5, h * 0.17)
      ..lineTo(w * 0.77, h * 0.27)
      ..quadraticBezierTo(w * 0.77, h * 0.59, w * 0.5, h * 0.83)
      ..quadraticBezierTo(w * 0.23, h * 0.59, w * 0.23, h * 0.27)
      ..close();

    final shieldFill = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.white, Color(0xFFDCEBFF)],
      ).createShader(Rect.fromLTWH(0, h * 0.17, w, h * 0.66))
      ..style = PaintingStyle.fill;

    canvas.drawPath(shieldPath, shieldFill);

    // Subtle inner cutout check mark in deep brand navy
    final checkPath = Path()
      ..moveTo(w * 0.38, h * 0.50)
      ..lineTo(w * 0.47, h * 0.59)
      ..lineTo(w * 0.63, h * 0.41);

    final checkPaint = Paint()
      ..color = AppColors.brandNavy
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.075
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(checkPath, checkPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
