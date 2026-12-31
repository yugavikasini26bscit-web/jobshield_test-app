import 'package:material_ui/material_ui.dart';

import '../../features/scanner/domain/entities/job_scan_result.dart';
import '../constants/app_constants.dart';
import '../theme/app_colors.dart';

/// Central helper mapping numeric scam risk scores to theme-aware styles.
abstract final class RiskScoreHelper {
  static RiskLevel levelFromScore(int score) {
    final clamped = score.clamp(0, 100);
    if (clamped < AppConstants.lowRiskThreshold) return RiskLevel.low;
    if (clamped < AppConstants.mediumRiskThreshold) return RiskLevel.medium;
    return RiskLevel.high;
  }

  static String label(RiskLevel level) => switch (level) {
    RiskLevel.low => 'Looks Safe',
    RiskLevel.medium => 'Caution',
    RiskLevel.high => 'High Risk',
  };

  static String recommendation(RiskLevel level) => switch (level) {
    RiskLevel.low =>
      'No major scam indicators detected. Still verify the official company website before sharing documents.',
    RiskLevel.medium =>
      'Some suspicious signals were found. Confirm the recruiter identity and avoid paying any fees.',
    RiskLevel.high =>
      'Strong signs of a fraudulent offer. Do not send money, banking details, or government IDs.',
  };

  static Color color(RiskLevel level, {Brightness? brightness}) {
    final isDark = brightness == Brightness.dark;
    return switch (level) {
      RiskLevel.low => isDark ? AppColors.safeDark : AppColors.safeLight,
      RiskLevel.medium =>
        isDark ? AppColors.cautionDark : AppColors.cautionLight,
      RiskLevel.high =>
        isDark ? AppColors.highRiskDark : AppColors.highRiskLight,
    };
  }

  static Color colorOf(BuildContext context, RiskLevel level) {
    final tokens = context.tokens;
    return switch (level) {
      RiskLevel.low => tokens.safeColor,
      RiskLevel.medium => tokens.cautionColor,
      RiskLevel.high => tokens.highRiskColor,
    };
  }

  static Color containerColor(RiskLevel level, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return switch (level) {
      RiskLevel.low =>
        isDark ? AppColors.safeContainerDark : AppColors.safeContainerLight,
      RiskLevel.medium =>
        isDark
            ? AppColors.cautionContainerDark
            : AppColors.cautionContainerLight,
      RiskLevel.high =>
        isDark
            ? AppColors.highRiskContainerDark
            : AppColors.highRiskContainerLight,
    };
  }

  static Color containerColorOf(BuildContext context, RiskLevel level) {
    final tokens = context.tokens;
    return switch (level) {
      RiskLevel.low => tokens.safeContainer,
      RiskLevel.medium => tokens.cautionContainer,
      RiskLevel.high => tokens.highRiskContainer,
    };
  }

  static IconData icon(RiskLevel level) => switch (level) {
    RiskLevel.low => Icons.verified_user_rounded,
    RiskLevel.medium => Icons.warning_amber_rounded,
    RiskLevel.high => Icons.gpp_bad_rounded,
  };
}
