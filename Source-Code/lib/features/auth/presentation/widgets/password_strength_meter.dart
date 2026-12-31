import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/usecases/password_validator.dart';

/// Animated password strength progress indicator and live requirement checklist.
class PasswordStrengthMeter extends StatelessWidget {
  const PasswordStrengthMeter({super.key, required this.password});

  final String password;

  Color _strengthColor(BuildContext context, int score) {
    final tokens = context.tokens;
    if (score <= 2) return tokens.highRiskColor;
    if (score <= 3) return tokens.cautionColor;
    return tokens.safeColor;
  }

  @override
  Widget build(BuildContext context) {
    final strength = AuthValidator.evaluatePassword(password);
    final accent = _strengthColor(context, strength.score);
    final textTheme = Theme.of(context).textTheme;
    final tokens = context.tokens;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: tokens.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: tokens.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Password strength',
                style: textTheme.labelMedium,
              ),
              const Spacer(),
              Text(
                password.isEmpty ? 'Enter password' : strength.label,
                style: textTheme.labelMedium?.copyWith(
                  color: password.isEmpty ? tokens.textMuted : accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: List.generate(5, (index) {
              final filled = password.isNotEmpty && index < strength.score;
              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: EdgeInsets.only(right: index == 4 ? 0 : 5),
                  height: 5,
                  decoration: BoxDecoration(
                    color: filled ? accent : tokens.borderColor,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: 6,
            children: [
              _RuleChip(label: '8+ chars', met: strength.hasMinLength),
              _RuleChip(label: 'Uppercase', met: strength.hasUppercase),
              _RuleChip(label: 'Lowercase', met: strength.hasLowercase),
              _RuleChip(label: 'Number', met: strength.hasDigit),
              _RuleChip(label: 'Symbol', met: strength.hasSpecialChar),
            ],
          ),
        ],
      ),
    );
  }
}

class _RuleChip extends StatelessWidget {
  const _RuleChip({required this.label, required this.met});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final color = met ? context.tokens.safeColor : context.tokens.textMuted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          met ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
          size: 14,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: met ? FontWeight.w700 : FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }
}
