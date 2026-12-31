import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Custom vector illustration for Slide 1: JobShield's mission & objective.
/// Responds smoothly as the user picks opportunity goals.
class ShieldMissionIllustration extends StatelessWidget {
  const ShieldMissionIllustration({super.key, this.goalCount = 1});

  final int goalCount;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = Theme.of(context).colorScheme;
    final cardSurface = Theme.of(context).cardTheme.color ?? colors.surface;
    final clampedGoals = goalCount.clamp(1, 4);

    return SizedBox(
      width: 244,
      height: 146,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft ambient backdrop halo
          Container(
            width: 156,
            height: 156,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  colors.primary.withValues(alpha: 0.16),
                  colors.secondary.withValues(alpha: 0.04),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          TweenAnimationBuilder<double>(
            key: ValueKey('mission_$clampedGoals'),
            tween: Tween<double>(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 520),
            curve: Curves.easeOutCubic,
            builder: (context, progress, _) {
              return CustomPaint(
                size: const Size(244, 146),
                painter: _RadarRingsPainter(
                  ringColor: colors.primary.withValues(alpha: 0.15),
                  accentColor: colors.secondary,
                  sweepProgress: 0.18 + (clampedGoals * 0.16 * progress),
                ),
              );
            },
          ),
          // Floating mini cards around the shield
          Positioned(
            left: 16,
            top: 26,
            child: _FloatingBadgeCard(
              icon: Icons.mark_email_read_outlined,
              color: colors.primary,
              background: cardSurface,
              borderColor: tokens.borderColor,
              highlighted: clampedGoals >= 1,
            ),
          ),
          Positioned(
            left: 24,
            bottom: 18,
            child: _FloatingBadgeCard(
              icon: Icons.shield_outlined,
              color: tokens.safeColor,
              background: cardSurface,
              borderColor: tokens.borderColor,
              size: 36,
              highlighted: clampedGoals >= 2,
            ),
          ),
          Positioned(
            right: 14,
            bottom: 24,
            child: _FloatingBadgeCard(
              icon: Icons.work_outline_rounded,
              color: colors.secondary,
              background: cardSurface,
              borderColor: tokens.borderColor,
              highlighted: clampedGoals >= 3,
            ),
          ),
          Positioned(
            right: 26,
            top: 18,
            child: _FloatingMiniDot(
              color: tokens.safeColor,
              icon: Icons.check_rounded,
              size: 28,
            ),
          ),
          Positioned(
            left: 72,
            top: 12,
            child: _FloatingMiniDot(
              color: tokens.cautionColor,
              icon: Icons.priority_high_rounded,
              size: 22,
            ),
          ),
          // Center gradient shield emblem with layered rim
          AnimatedScale(
            scale: 1.0 + ((clampedGoals - 1) * 0.025),
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutBack,
            child: Container(
              width: 90,
              height: 90,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cardSurface,
                boxShadow: [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.28),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: tokens.heroGradient,
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.verified_user_rounded,
                  color: Colors.white,
                  size: 42,
                ),
              ),
            ),
          ),
          // Goal count pill tucked cleanly under the shield
          Positioned(
            bottom: 4,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: Container(
                key: ValueKey('goal_count_$clampedGoals'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: cardSurface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: colors.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: Text(
                  clampedGoals == 1
                      ? '1 focus selected'
                      : '$clampedGoals focuses selected',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: colors.primary,
                  ),
                ),
              ),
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
        Theme.of(context).cardTheme.color ??
        Theme.of(context).colorScheme.surface;
    final textTheme = Theme.of(context).textTheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      width: 268,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.42), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.16),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 240),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: Column(
          key: ValueKey('preview_$showScam'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    showScam
                        ? Icons.gpp_bad_rounded
                        : Icons.verified_user_rounded,
                    color: accent,
                    size: 20,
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
                        style: textTheme.labelLarge,
                      ),
                      Text(
                        showScam
                            ? 'hr2026@gmail.com'
                            : 'careers@acmesoftware.com',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    showScam ? '92' : '0',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Highlighted message preview strip
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: tokens.surfaceElevated,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text.rich(
                TextSpan(
                  style: textTheme.bodySmall?.copyWith(fontSize: 11.2),
                  children: showScam
                      ? [
                          const TextSpan(text: 'Pay a '),
                          TextSpan(
                            text: 'registration fee',
                            style: TextStyle(
                              color: accent,
                              fontWeight: FontWeight.w700,
                              backgroundColor: bg,
                            ),
                          ),
                          const TextSpan(text: ' & interview on '),
                          TextSpan(
                            text: 'Telegram',
                            style: TextStyle(
                              color: accent,
                              fontWeight: FontWeight.w700,
                              backgroundColor: bg,
                            ),
                          ),
                          const TextSpan(text: ' today.'),
                        ]
                      : [
                          const TextSpan(text: 'Apply via our '),
                          TextSpan(
                            text: 'official portal',
                            style: TextStyle(
                              color: accent,
                              fontWeight: FontWeight.w700,
                              backgroundColor: bg,
                            ),
                          ),
                          const TextSpan(text: ' · team interview & '),
                          TextSpan(
                            text: 'code review',
                            style: TextStyle(
                              color: accent,
                              fontWeight: FontWeight.w700,
                              backgroundColor: bg,
                            ),
                          ),
                          const TextSpan(text: '.'),
                        ],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    showScam
                        ? Icons.warning_amber_rounded
                        : Icons.check_circle_rounded,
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
                        fontSize: 11.2,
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
      ),
    );
  }
}

/// Custom vector gauge illustration for Slide 3: Color-coded risk score meter
/// with radial ticks and animated needle indicator.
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
    final tokens = context.tokens;
    final surface =
        Theme.of(context).cardTheme.color ??
        Theme.of(context).colorScheme.surface;

    return SizedBox(
      width: 210,
      height: 146,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: score / 100),
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
        builder: (context, progress, _) {
          return CustomPaint(
            painter: _SemiGaugePainter(
              progress: progress,
              activeColor: accentColor,
              safeColor: tokens.safeColor,
              cautionColor: tokens.cautionColor,
              highRiskColor: tokens.highRiskColor,
              hubColor: surface,
            ),
            child: Align(
              alignment: const Alignment(0, 0.86),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${(progress * 100).round()}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: accentColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      label.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                        color: accentColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Custom interactive hub-and-spoke illustration for Slide 4: JobShield's toolkit.
class ToolkitFeaturesIllustration extends StatelessWidget {
  const ToolkitFeaturesIllustration({super.key, required this.activeIndex});

  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = Theme.of(context).colorScheme;
    final cardSurface = Theme.of(context).cardTheme.color ?? colors.surface;

    final nodes = [
      (
        icon: Icons.document_scanner_rounded,
        color: colors.primary,
        alignment: const Alignment(-0.88, -0.58),
      ),
      (
        icon: Icons.history_rounded,
        color: colors.secondary,
        alignment: const Alignment(0.88, -0.58),
      ),
      (
        icon: Icons.menu_book_rounded,
        color: tokens.cautionColor,
        alignment: const Alignment(-0.88, 0.58),
      ),
      (
        icon: Icons.dashboard_rounded,
        color: tokens.safeColor,
        alignment: const Alignment(0.88, 0.58),
      ),
    ];

    final activeColor = nodes[activeIndex.clamp(0, nodes.length - 1)].color;

    return SizedBox(
      width: 248,
      height: 158,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(248, 158),
            painter: _ToolkitLinksPainter(
              activeIndex: activeIndex,
              activeColor: activeColor,
              inactiveColor: tokens.borderColor,
            ),
          ),
          // Center shield hub
          AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: cardSurface,
              border: Border.all(
                color: activeColor.withValues(alpha: 0.45),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: activeColor.withValues(alpha: 0.24),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(
              Icons.shield_rounded,
              color: activeColor,
              size: 30,
            ),
          ),
          // Four feature nodes
          for (var i = 0; i < nodes.length; i++)
            Align(
              alignment: nodes[i].alignment,
              child: AnimatedScale(
                scale: i == activeIndex ? 1.16 : 0.94,
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutBack,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: i == activeIndex ? nodes[i].color : cardSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: i == activeIndex
                          ? nodes[i].color
                          : tokens.borderColor,
                      width: 1.4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (i == activeIndex
                                ? nodes[i].color
                                : Colors.black)
                            .withValues(alpha: i == activeIndex ? 0.28 : 0.06),
                        blurRadius: i == activeIndex ? 14 : 8,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Icon(
                    nodes[i].icon,
                    color: i == activeIndex ? Colors.white : nodes[i].color,
                    size: 23,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Custom illustration for Slide 5: Offline local privacy vault.
class PrivacyVaultIllustration extends StatelessWidget {
  const PrivacyVaultIllustration({super.key, required this.strictEnabled});

  final bool strictEnabled;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = Theme.of(context).colorScheme;
    final cardSurface = Theme.of(context).cardTheme.color ?? colors.surface;
    final accent = strictEnabled ? tokens.safeColor : colors.primary;

    return SizedBox(
      width: 236,
      height: 140,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 132,
            height: 132,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: 0.08),
              border: Border.all(
                color: accent.withValues(alpha: 0.18),
                width: 1.4,
              ),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 102,
            height: 102,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: 0.12),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.34),
                  blurRadius: 20,
                  offset: const Offset(0, 9),
                ),
              ],
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: Icon(
                strictEnabled
                    ? Icons.enhanced_encryption_rounded
                    : Icons.lock_rounded,
                key: ValueKey('lock_$strictEnabled'),
                color: Colors.white,
                size: 38,
              ),
            ),
          ),
          Positioned(
            left: 14,
            bottom: 34,
            child: _FloatingBadgeCard(
              icon: Icons.wifi_off_rounded,
              color: colors.secondary,
              background: cardSurface,
              borderColor: tokens.borderColor,
              highlighted: true,
            ),
          ),
          Positioned(
            right: 14,
            top: 20,
            child: _FloatingBadgeCard(
              icon: Icons.phone_android_rounded,
              color: colors.primary,
              background: cardSurface,
              borderColor: tokens.borderColor,
              highlighted: true,
            ),
          ),
          Positioned(
            left: 26,
            top: 22,
            child: _FloatingBadgeCard(
              icon: Icons.cloud_off_rounded,
              color: accent,
              background: cardSurface,
              borderColor: tokens.borderColor,
              size: 34,
              highlighted: strictEnabled,
            ),
          ),
          Positioned(
            bottom: 2,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
              decoration: BoxDecoration(
                color: cardSurface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: accent.withValues(alpha: 0.35)),
              ),
              child: Text(
                strictEnabled
                    ? 'Strict Protection Active'
                    : 'Standard Protection Active',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: accent,
                ),
              ),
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
    this.size = 40,
    this.highlighted = false,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final Color borderColor;
  final double size;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.3),
        border: Border.all(
          color: highlighted ? color.withValues(alpha: 0.45) : borderColor,
          width: highlighted ? 1.4 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: (highlighted ? color : Colors.black).withValues(
              alpha: highlighted ? 0.16 : 0.08,
            ),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, size: size * 0.5, color: color),
    );
  }
}

class _FloatingMiniDot extends StatelessWidget {
  const _FloatingMiniDot({
    required this.color,
    required this.icon,
    this.size = 26,
  });

  final Color color;
  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.28),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Icon(icon, size: size * 0.54, color: Colors.white),
    );
  }
}

class _RadarRingsPainter extends CustomPainter {
  _RadarRingsPainter({
    required this.ringColor,
    required this.accentColor,
    required this.sweepProgress,
  });

  final Color ringColor;
  final Color accentColor;
  final double sweepProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final ringPaint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    canvas.drawCircle(center, 54, ringPaint);
    canvas.drawCircle(
      center,
      74,
      ringPaint..color = ringColor.withValues(alpha: 0.09),
    );

    // Subtle radar progress arc on outer ring
    final arcPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 54),
      -math.pi / 2,
      math.pi * 2 * sweepProgress.clamp(0.0, 1.0),
      false,
      arcPaint,
    );

    final dotPaint = Paint()..color = accentColor.withValues(alpha: 0.7);
    canvas.drawCircle(center + const Offset(-72, 24), 3.8, dotPaint);
    canvas.drawCircle(center + const Offset(72, -16), 3.4, dotPaint);
    canvas.drawCircle(center + const Offset(48, -56), 2.5, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _RadarRingsPainter oldDelegate) =>
      oldDelegate.ringColor != ringColor ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.sweepProgress != sweepProgress;
}

class _SemiGaugePainter extends CustomPainter {
  _SemiGaugePainter({
    required this.progress,
    required this.activeColor,
    required this.safeColor,
    required this.cautionColor,
    required this.highRiskColor,
    required this.hubColor,
  });

  final double progress;
  final Color activeColor;
  final Color safeColor;
  final Color cautionColor;
  final Color highRiskColor;
  final Color hubColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 14.0;
    final center = Offset(size.width / 2, size.height * 0.72);
    final radius = math.min(size.width / 2, size.height * 0.68) - strokeWidth;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Background zone segments (Safe 0-30%, Caution 30-60%, High Risk 60-100%)
    final segPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    segPaint.color = safeColor.withValues(alpha: 0.22);
    canvas.drawArc(rect, math.pi, math.pi * 0.29, false, segPaint);

    segPaint.color = cautionColor.withValues(alpha: 0.22);
    canvas.drawArc(rect, math.pi * 1.31, math.pi * 0.28, false, segPaint);

    segPaint.color = highRiskColor.withValues(alpha: 0.22);
    canvas.drawArc(rect, math.pi * 1.61, math.pi * 0.39, false, segPaint);

    // Active progress arc
    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    if (progress > 0) {
      canvas.drawArc(
        rect,
        math.pi,
        math.pi * progress.clamp(0.0, 1.0),
        false,
        activePaint,
      );
    }

    // Inner tick marks
    final tickPaint = Paint()
      ..color = activeColor.withValues(alpha: 0.28)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i <= 10; i++) {
      final angle = math.pi + (math.pi * i / 10);
      final inner = Offset(
        center.dx + math.cos(angle) * (radius - 16),
        center.dy + math.sin(angle) * (radius - 16),
      );
      final outer = Offset(
        center.dx + math.cos(angle) * (radius - 10),
        center.dy + math.sin(angle) * (radius - 10),
      );
      canvas.drawLine(inner, outer, tickPaint);
    }

    // Animated pointer needle
    final needleAngle = math.pi + (math.pi * progress.clamp(0.0, 1.0));
    final needleTip = Offset(
      center.dx + math.cos(needleAngle) * (radius - 20),
      center.dy + math.sin(needleAngle) * (radius - 20),
    );
    final needlePaint = Paint()
      ..color = activeColor
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, needleTip, needlePaint);

    // Center hub cap
    canvas.drawCircle(center, 8.5, Paint()..color = activeColor);
    canvas.drawCircle(center, 4, Paint()..color = hubColor);
  }

  @override
  bool shouldRepaint(covariant _SemiGaugePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.activeColor != activeColor ||
      oldDelegate.safeColor != safeColor ||
      oldDelegate.cautionColor != cautionColor ||
      oldDelegate.highRiskColor != highRiskColor ||
      oldDelegate.hubColor != hubColor;
}

class _ToolkitLinksPainter extends CustomPainter {
  _ToolkitLinksPainter({
    required this.activeIndex,
    required this.activeColor,
    required this.inactiveColor,
  });

  final int activeIndex;
  final Color activeColor;
  final Color inactiveColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final targets = [
      Offset(size.width * 0.16, size.height * 0.25),
      Offset(size.width * 0.84, size.height * 0.25),
      Offset(size.width * 0.16, size.height * 0.75),
      Offset(size.width * 0.84, size.height * 0.75),
    ];

    for (var i = 0; i < targets.length; i++) {
      final isActive = i == activeIndex;
      final paint = Paint()
        ..color = isActive ? activeColor.withValues(alpha: 0.72) : inactiveColor
        ..strokeWidth = isActive ? 2.6 : 1.5
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(center, targets[i], paint);
    }

    // Subtle outer orbit circle
    canvas.drawCircle(
      center,
      58,
      Paint()
        ..color = activeColor.withValues(alpha: 0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(covariant _ToolkitLinksPainter oldDelegate) =>
      oldDelegate.activeIndex != activeIndex ||
      oldDelegate.activeColor != activeColor ||
      oldDelegate.inactiveColor != inactiveColor;
}
