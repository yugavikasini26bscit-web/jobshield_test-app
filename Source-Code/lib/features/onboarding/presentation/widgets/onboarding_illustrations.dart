import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Custom vector illustration for Slide 1: JobShield's mission & objective.
class ShieldMissionIllustration extends StatelessWidget {
  const ShieldMissionIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      width: 210,
      height: 150,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(210, 150),
            painter: _RadarRingsPainter(
              color: colors.primary.withValues(alpha: 0.14),
              dotColor: colors.secondary,
            ),
          ),
          // Floating mini offer cards
          Positioned(
            left: 16,
            top: 26,
            child: _FloatingBadgeCard(
              icon: Icons.mark_email_read_outlined,
              color: colors.primary,
              background: Theme.of(context).cardTheme.color ?? colors.surface,
              borderColor: tokens.borderColor,
            ),
          ),
          Positioned(
            right: 16,
            bottom: 24,
            child: _FloatingBadgeCard(
              icon: Icons.work_outline_rounded,
              color: colors.secondary,
              background: Theme.of(context).cardTheme.color ?? colors.surface,
              borderColor: tokens.borderColor,
            ),
          ),
          Positioned(
            right: 26,
            top: 18,
            child: _FloatingMiniDot(color: tokens.safeColor, icon: Icons.check),
          ),
          // Center shield emblem
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: tokens.heroGradient,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: colors.primary.withValues(alpha: 0.32),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.verified_user_rounded,
              color: Colors.white,
              size: 40,
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom illustration for Slide 2: Interactive scam pattern scanning.
class ScamDetectionIllustration extends StatelessWidget {
  const ScamDetectionIllustration({super.key, required this.showScam});

  final bool showScam;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final accent = showScam ? tokens.highRiskColor : tokens.safeColor;
    final bg = showScam ? tokens.highRiskContainer : tokens.safeContainer;
    final surface =
        Theme.of(context).cardTheme.color ?? Theme.of(context).colorScheme.surface;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      width: 240,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.38), width: 1.4),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  showScam
                      ? Icons.gpp_bad_rounded
                      : Icons.verified_user_rounded,
                  color: accent,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      showScam ? 'FastHire Data Entry' : 'Acme Flutter Team',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    Text(
                      showScam
                          ? 'hr2026@gmail.com'
                          : 'careers@acmesoftware.com',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  showScam ? Icons.warning_amber_rounded : Icons.check_circle_rounded,
                  size: 16,
                  color: accent,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    showScam
                        ? 'High Risk (92) · Fee & Telegram'
                        : 'Looks Safe (0) · Verified Domain',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom vector gauge illustration for Slide 3: Risk score explanation.
class RiskMeterIllustration extends StatelessWidget {
  const RiskMeterIllustration({
    super.key,
    required this.score,
    required this.accentColor,
    required this.label,
  });

  final int score;
  final Color accentColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    final trackColor = Theme.of(
      context,
    ).colorScheme.outlineVariant.withValues(alpha: 0.45);
    return SizedBox(
      width: 158,
      height: 124,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: score / 100),
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
        builder: (context, progress, _) {
          return CustomPaint(
            painter: _SemiGaugePainter(
              progress: progress,
              activeColor: accentColor,
              trackColor: trackColor,
            ),
            child: Align(
              alignment: const Alignment(0, 0.45),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${(progress * 100).round()}',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: accentColor,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: accentColor,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Custom illustration for Slide 4: Offline local privacy vault.
class PrivacyVaultIllustration extends StatelessWidget {
  const PrivacyVaultIllustration({super.key, required this.strictEnabled});

  final bool strictEnabled;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = Theme.of(context).colorScheme;
    final accent = strictEnabled ? tokens.safeColor : colors.primary;

    return SizedBox(
      width: 190,
      height: 132,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 118,
            height: 118,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: 0.11),
              border: Border.all(
                color: accent.withValues(alpha: 0.25),
                width: 1.5,
              ),
            ),
          ),
          Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.3),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(
              strictEnabled ? Icons.enhanced_encryption_rounded : Icons.lock_rounded,
              color: Colors.white,
              size: 38,
            ),
          ),
          Positioned(
            left: 16,
            bottom: 18,
            child: _FloatingBadgeCard(
              icon: Icons.wifi_off_rounded,
              color: colors.secondary,
              background: Theme.of(context).cardTheme.color ?? colors.surface,
              borderColor: tokens.borderColor,
            ),
          ),
          Positioned(
            right: 16,
            top: 16,
            child: _FloatingBadgeCard(
              icon: Icons.phone_android_rounded,
              color: colors.primary,
              background: Theme.of(context).cardTheme.color ?? colors.surface,
              borderColor: tokens.borderColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingBadgeCard extends StatelessWidget {
  const _FloatingBadgeCard({
    required this.icon,
    required this.color,
    required this.background,
    required this.borderColor,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }
}

class _FloatingMiniDot extends StatelessWidget {
  const _FloatingMiniDot({required this.color, required this.icon});

  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Icon(icon, size: 14, color: Colors.white),
    );
  }
}

class _RadarRingsPainter extends CustomPainter {
  _RadarRingsPainter({required this.color, required this.dotColor});

  final Color color;
  final Color dotColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawCircle(center, 54, paint);
    canvas.drawCircle(center, 72, paint..color = color.withValues(alpha: 0.08));

    final dotPaint = Paint()..color = dotColor.withValues(alpha: 0.65);
    canvas.drawCircle(center + const Offset(-64, 24), 4, dotPaint);
    canvas.drawCircle(center + const Offset(62, -16), 3.5, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _RadarRingsPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.dotColor != dotColor;
}

class _SemiGaugePainter extends CustomPainter {
  _SemiGaugePainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
  });

  final double progress;
  final Color activeColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 14.0;
    final center = Offset(size.width / 2, size.height * 0.72);
    final radius = (size.width - strokeWidth) / 2 - 4;
    const startAngle = math.pi;
    const sweepAngle = math.pi;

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
    canvas.drawArc(rect, startAngle, sweepAngle, false, trackPaint);
    if (progress > 0) {
      canvas.drawArc(
        rect,
        startAngle,
        sweepAngle * progress.clamp(0.0, 1.0),
        false,
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SemiGaugePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.activeColor != activeColor ||
      oldDelegate.trackColor != trackColor;
}
