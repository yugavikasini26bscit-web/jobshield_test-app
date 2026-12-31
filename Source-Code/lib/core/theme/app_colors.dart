import 'package:material_ui/material_ui.dart';

/// Semantic brand and risk-assessment color palette for JobShield.
abstract final class AppColors {
  // Primary trust & security brand colors
  static const Color brandPrimary = Color(0xFF0F4C81);
  static const Color brandSecondary = Color(0xFF1B8A7F);
  static const Color brandNavy = Color(0xFF0B2545);

  // Light theme surfaces
  static const Color lightBackground = Color(0xFFF4F7FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFDCE4EE);

  // Dark theme surfaces
  static const Color darkBackground = Color(0xFF0B131E);
  static const Color darkSurface = Color(0xFF132030);
  static const Color darkBorder = Color(0xFF24364C);

  // Semantic risk levels
  static const Color safe = Color(0xFF15803D);
  static const Color safeContainerLight = Color(0xFFDCFCE7);
  static const Color safeContainerDark = Color(0xFF113823);

  static const Color caution = Color(0xFFB45309);
  static const Color cautionContainerLight = Color(0xFFFEF3C7);
  static const Color cautionContainerDark = Color(0xFF3F2B0D);

  static const Color highRisk = Color(0xFFB91C1C);
  static const Color highRiskContainerLight = Color(0xFFFEE2E2);
  static const Color highRiskContainerDark = Color(0xFF451414);
}
