import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../features/scanner/domain/entities/job_scan_result.dart';
import '../utils/risk_score_helper.dart';

/// Refined circular gauge painting a smooth scam risk arc (0–100).
class RiskGauge extends StatelessWidget {
  const RiskGauge({
    super.key,
    required this.score,
    required this.level,
    this.size = 156,
  });

  final int score;
  final RiskLevel level;
  final double size;

  @override
  Widget build(BuildContext context) {
    final activeColor = RiskScoreHelper.colorOf(context, level);
    final containerBg = RiskScoreHelper.containerColorOf(context, level);
    final trackColor = Theme.of(
      context,
    ).colorScheme.outlineVariant.withValues(alpha: 0.55);
    final textTheme = Theme.of(context).textTheme;

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RiskGaugePainter(
          progress: (score.clamp(0, 100)) / 100,
          activeColor: activeColor,
          trackColor: trackColor,
          glowColor: containerBg,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$score',
                style: textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: activeColor,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'RISK / 100',
                style: textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.9,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RiskGaugePainter extends CustomPainter {
  _RiskGaugePainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
    required this.glowColor,
  });

  final double progress;
  final Color activeColor;
  final Color trackColor;
  final Color glowColor;

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = size.width * 0.088;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth * 1.4) / 2;
    const startAngle = math.pi * 0.75;
    const totalSweep = math.pi * 1.5;

    final innerFill = Paint()
      ..color = glowColor.withValues(alpha: 0.42)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius - strokeWidth * 0.78, innerFill);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(rect, startAngle, totalSweep, false, trackPaint);
    if (progress > 0) {
      final glowPaint = Paint()
        ..color = activeColor.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth * 1.65
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawArc(rect, startAngle, totalSweep * progress, false, glowPaint);
      canvas.drawArc(
        rect,
        startAngle,
        totalSweep * progress,
        false,
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RiskGaugePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.glowColor != glowColor;
  }
}
