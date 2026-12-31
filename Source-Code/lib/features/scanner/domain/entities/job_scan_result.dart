import 'red_flag.dart';

/// Overall risk classification for a scanned job offer.
enum RiskLevel { low, medium, high }

/// Immutable domain entity representing one analyzed job offer.
class JobScanResult {
  const JobScanResult({
    required this.id,
    required this.jobTitle,
    required this.companyName,
    required this.description,
    required this.riskScore,
    required this.riskLevel,
    required this.redFlags,
    required this.scannedAt,
    this.recruiterEmail,
    this.sourceUrl,
  });

  final String id;
  final String jobTitle;
  final String companyName;
  final String description;
  final int riskScore;
  final RiskLevel riskLevel;
  final List<RedFlag> redFlags;
  final DateTime scannedAt;
  final String? recruiterEmail;
  final String? sourceUrl;

  bool get isFlagged => riskLevel != RiskLevel.low;
}
