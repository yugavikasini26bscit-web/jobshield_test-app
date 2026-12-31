import 'package:material_ui/material_ui.dart';

/// Refined color palette powering JobShield's light and dark Material 3 themes.
abstract final class AppColors {
  // Brand identity: Midnight Navy -> Royal Indigo -> Electric Teal
  static const Color brandNavy = Color(0xFF0A1D3B);
  static const Color brandPrimary = Color(0xFF1D4ED8);
  static const Color brandPrimaryDark = Color(0xFF60A5FA);
  static const Color brandSecondary = Color(0xFF0D9488);
  static const Color brandSecondaryDark = Color(0xFF2DD4BF);
  static const Color brandAccent = Color(0xFF38BDF8);

  // Light theme neutrals
  static const Color lightBackground = Color(0xFFF5F7FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFEEF2F8);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);

  // Dark theme neutrals
  static const Color darkBackground = Color(0xFF080E1A);
  static const Color darkSurface = Color(0xFF111A2B);
  static const Color darkSurfaceElevated = Color(0xFF19243A);
  static const Color darkBorder = Color(0xFF24324B);
  static const Color darkTextPrimary = Color(0xFFF1F5F9);
  static const Color darkTextSecondary = Color(0xFF94A3B8);

  // Semantic risk colors (light / dark foregrounds & tinted containers)
  static const Color safeLight = Color(0xFF15803D);
  static const Color safeDark = Color(0xFF4ADE80);
  static const Color safeContainerLight = Color(0xFFDCFCE7);
  static const Color safeContainerDark = Color(0xFF0F3522);

  static const Color cautionLight = Color(0xFFB45309);
  static const Color cautionDark = Color(0xFFFBBF24);
  static const Color cautionContainerLight = Color(0xFFFEF3C7);
  static const Color cautionContainerDark = Color(0xFF3B280A);

  static const Color highRiskLight = Color(0xFFBE123C);
  static const Color highRiskDark = Color(0xFFFB7185);
  static const Color highRiskContainerLight = Color(0xFFFFE4E6);
  static const Color highRiskContainerDark = Color(0xFF421420);

  // Backwards-compatible aliases for quick references
  static const Color safe = safeLight;
  static const Color caution = cautionLight;
  static const Color highRisk = highRiskLight;

  static const List<Color> lightHeroGradient = [
    Color(0xFF0A1D3B),
    Color(0xFF1E3A8A),
    Color(0xFF0F766E),
  ];

  static const List<Color> darkHeroGradient = [
    Color(0xFF0E2347),
    Color(0xFF172554),
    Color(0xFF115E59),
  ];
}

/// Custom [ThemeExtension] exposing consistent semantic tokens across themes.
@immutable
class JobShieldThemeTokens extends ThemeExtension<JobShieldThemeTokens> {
  const JobShieldThemeTokens({
    required this.borderColor,
    required this.surfaceElevated,
    required this.textMuted,
    required this.heroGradient,
    required this.safeColor,
    required this.safeContainer,
    required this.cautionColor,
    required this.cautionContainer,
    required this.highRiskColor,
    required this.highRiskContainer,
    required this.cardShadow,
  });

  final Color borderColor;
  final Color surfaceElevated;
  final Color textMuted;
  final List<Color> heroGradient;
  final Color safeColor;
  final Color safeContainer;
  final Color cautionColor;
  final Color cautionContainer;
  final Color highRiskColor;
  final Color highRiskContainer;
  final List<BoxShadow> cardShadow;

  static const JobShieldThemeTokens light = JobShieldThemeTokens(
    borderColor: AppColors.lightBorder,
    surfaceElevated: AppColors.lightSurfaceElevated,
    textMuted: AppColors.lightTextSecondary,
    heroGradient: AppColors.lightHeroGradient,
    safeColor: AppColors.safeLight,
    safeContainer: AppColors.safeContainerLight,
    cautionColor: AppColors.cautionLight,
    cautionContainer: AppColors.cautionContainerLight,
    highRiskColor: AppColors.highRiskLight,
    highRiskContainer: AppColors.highRiskContainerLight,
    cardShadow: [
      BoxShadow(
        color: Color(0x0B0F172A),
        blurRadius: 18,
        offset: Offset(0, 6),
      ),
    ],
  );

  static const JobShieldThemeTokens dark = JobShieldThemeTokens(
    borderColor: AppColors.darkBorder,
    surfaceElevated: AppColors.darkSurfaceElevated,
    textMuted: AppColors.darkTextSecondary,
    heroGradient: AppColors.darkHeroGradient,
    safeColor: AppColors.safeDark,
    safeContainer: AppColors.safeContainerDark,
    cautionColor: AppColors.cautionDark,
    cautionContainer: AppColors.cautionContainerDark,
    highRiskColor: AppColors.highRiskDark,
    highRiskContainer: AppColors.highRiskContainerDark,
    cardShadow: [
      BoxShadow(
        color: Color(0x33000000),
        blurRadius: 18,
        offset: Offset(0, 8),
      ),
    ],
  );

  @override
  JobShieldThemeTokens copyWith({
    Color? borderColor,
    Color? surfaceElevated,
    Color? textMuted,
    List<Color>? heroGradient,
    Color? safeColor,
    Color? safeContainer,
    Color? cautionColor,
    Color? cautionContainer,
    Color? highRiskColor,
    Color? highRiskContainer,
    List<BoxShadow>? cardShadow,
  }) {
    return JobShieldThemeTokens(
      borderColor: borderColor ?? this.borderColor,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      textMuted: textMuted ?? this.textMuted,
      heroGradient: heroGradient ?? this.heroGradient,
      safeColor: safeColor ?? this.safeColor,
      safeContainer: safeContainer ?? this.safeContainer,
      cautionColor: cautionColor ?? this.cautionColor,
      cautionContainer: cautionContainer ?? this.cautionContainer,
      highRiskColor: highRiskColor ?? this.highRiskColor,
      highRiskContainer: highRiskContainer ?? this.highRiskContainer,
      cardShadow: cardShadow ?? this.cardShadow,
    );
  }

  @override
  JobShieldThemeTokens lerp(
    covariant ThemeExtension<JobShieldThemeTokens>? other,
    double t,
  ) {
    if (other is! JobShieldThemeTokens) return this;
    return JobShieldThemeTokens(
      borderColor: Color.lerp(borderColor, other.borderColor, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      heroGradient: t < 0.5 ? heroGradient : other.heroGradient,
      safeColor: Color.lerp(safeColor, other.safeColor, t)!,
      safeContainer: Color.lerp(safeContainer, other.safeContainer, t)!,
      cautionColor: Color.lerp(cautionColor, other.cautionColor, t)!,
      cautionContainer: Color.lerp(cautionContainer, other.cautionContainer, t)!,
      highRiskColor: Color.lerp(highRiskColor, other.highRiskColor, t)!,
      highRiskContainer: Color.lerp(
        highRiskContainer,
        other.highRiskContainer,
        t,
      )!,
      cardShadow: t < 0.5 ? cardShadow : other.cardShadow,
    );
  }
}

/// Convenience getter for reading [JobShieldThemeTokens] from [BuildContext].
extension JobShieldThemeContext on BuildContext {
  JobShieldThemeTokens get tokens {
    final ext = Theme.of(this).extension<JobShieldThemeTokens>();
    if (ext != null) return ext;
    return Theme.of(this).brightness == Brightness.dark
        ? JobShieldThemeTokens.dark
        : JobShieldThemeTokens.light;
  }
}
