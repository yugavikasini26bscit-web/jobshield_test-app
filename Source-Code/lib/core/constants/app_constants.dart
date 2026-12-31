/// Application-wide constants shared across features.
abstract final class AppConstants {
  static const String appName = 'JobShield';
  static const String appTagline = 'Spot fake offers before you apply';
  static const String appVersion = '1.0.0';

  /// Risk score thresholds (0 = safest, 100 = highest scam risk).
  static const int lowRiskThreshold = 30;
  static const int mediumRiskThreshold = 60;

  /// Maximum number of saved scans retained locally.
  static const int maxSavedScans = 100;

  /// Minimum characters required for a job description scan.
  static const int minDescriptionLength = 20;
}
