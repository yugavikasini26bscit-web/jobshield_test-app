import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Displays the custom theme-aware educational illustration for a learning module.
class LearningModuleIllustration extends StatelessWidget {
  const LearningModuleIllustration({
    super.key,
    required this.moduleId,
    this.height = 112,
  });

  final String moduleId;
  final double height;

  @override
  Widget build(BuildContext context) {
    final child = switch (moduleId) {
      'verify_employer' => const _EmployerVerifyArt(),
      'never_pay_fees' => const _PaymentGuardArt(),
      'protect_identity' => const _IdentityVaultArt(),
      'watch_interview_flow' => const _InterviewFlowArt(),
      _ => const _EmployerVerifyArt(),
    };

    return SizedBox(
      width: double.infinity,
      height: height,
      child: child,
    );
  }
}

class _IllustrationBackdrop extends StatelessWidget {
  const _IllustrationBackdrop({
    required this.accent,
    required this.child,
  });

  final Color accent;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.14),
            accent.withValues(alpha: 0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: accent.withValues(alpha: 0.22),
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            right: -14,
            top: -14,
            child: Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: 0.09),
              ),
            ),
          ),
          Positioned(
            left: -12,
            bottom: -18,
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: tokens.borderColor.withValues(alpha: 0.35),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: child,
          ),
        ],
      ),
    );
  }
}

class _EmployerVerifyArt extends StatelessWidget {
  const _EmployerVerifyArt();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final cardBg = Theme.of(context).cardTheme.color ?? colors.surface;

    return _IllustrationBackdrop(
      accent: colors.primary,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: tokens.safeColor.withValues(alpha: 0.4)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle_rounded,
                      size: 16, color: tokens.safeColor),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      '@company.com',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: tokens.safeColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: colors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.domain_verification_rounded,
              color: Colors.white,
              size: 19,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(
                  color: tokens.highRiskColor.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.cancel_rounded,
                      size: 16, color: tokens.highRiskColor),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      '@gmail.com',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: tokens.highRiskColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentGuardArt extends StatelessWidget {
  const _PaymentGuardArt();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final cardBg =
        Theme.of(context).cardTheme.color ??
        Theme.of(context).colorScheme.surface;

    return _IllustrationBackdrop(
      accent: tokens.highRiskColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _MiniTagBox(
            icon: Icons.card_giftcard_rounded,
            color: tokens.highRiskColor,
            background: cardBg,
          ),
          const SizedBox(width: 10),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: tokens.highRiskColor,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: tokens.highRiskColor.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.money_off_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(width: 10),
          _MiniTagBox(
            icon: Icons.currency_bitcoin_rounded,
            color: tokens.cautionColor,
            background: cardBg,
          ),
        ],
      ),
    );
  }
}

class _IdentityVaultArt extends StatelessWidget {
  const _IdentityVaultArt();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final cardBg = Theme.of(context).cardTheme.color ?? colors.surface;

    return _IllustrationBackdrop(
      accent: tokens.safeColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _MiniTagBox(
            icon: Icons.badge_outlined,
            color: colors.primary,
            background: cardBg,
          ),
          const SizedBox(width: 10),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: tokens.safeColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: tokens.safeColor.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.lock_person_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 10),
          _MiniTagBox(
            icon: Icons.password_rounded,
            color: colors.secondary,
            background: cardBg,
          ),
        ],
      ),
    );
  }
}

class _InterviewFlowArt extends StatelessWidget {
  const _InterviewFlowArt();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final cardBg = Theme.of(context).cardTheme.color ?? colors.surface;

    return _IllustrationBackdrop(
      accent: tokens.cautionColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _FlowStepDot(
            icon: Icons.description_outlined,
            label: 'Apply',
            color: colors.primary,
            background: cardBg,
          ),
          _FlowConnector(color: tokens.borderColor),
          _FlowStepDot(
            icon: Icons.video_call_rounded,
            label: 'Interview',
            color: colors.secondary,
            background: cardBg,
          ),
          _FlowConnector(color: tokens.borderColor),
          _FlowStepDot(
            icon: Icons.verified_rounded,
            label: 'Offer',
            color: tokens.safeColor,
            background: cardBg,
          ),
        ],
      ),
    );
  }
}

class _MiniTagBox extends StatelessWidget {
  const _MiniTagBox({
    required this.icon,
    required this.color,
    required this.background,
  });

  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }
}

class _FlowStepDot extends StatelessWidget {
  const _FlowStepDot({
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: background,
            shape: BoxShape.circle,
            border: Border.all(color: color.withValues(alpha: 0.45), width: 1.5),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _FlowConnector extends StatelessWidget {
  const _FlowConnector({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 2,
      margin: const EdgeInsets.only(bottom: 14, left: 4, right: 4),
      color: color,
    );
  }
}
