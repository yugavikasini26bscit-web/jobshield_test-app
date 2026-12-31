import '../../domain/entities/job_scan_result.dart';
import '../../domain/entities/red_flag.dart';

/// Data transfer model handling JSON serialization for [JobScanResult].
class JobScanResultModel extends JobScanResult {
  const JobScanResultModel({
    required super.id,
    required super.jobTitle,
    required super.companyName,
    required super.description,
    required super.riskScore,
    required super.riskLevel,
    required super.redFlags,
    required super.scannedAt,
    super.recruiterEmail,
    super.sourceUrl,
  });

  factory JobScanResultModel.fromEntity(JobScanResult entity) {
    return JobScanResultModel(
      id: entity.id,
      jobTitle: entity.jobTitle,
      companyName: entity.companyName,
      description: entity.description,
      riskScore: entity.riskScore,
      riskLevel: entity.riskLevel,
      redFlags: entity.redFlags,
      scannedAt: entity.scannedAt,
      recruiterEmail: entity.recruiterEmail,
      sourceUrl: entity.sourceUrl,
    );
  }

  factory JobScanResultModel.fromJson(Map<String, dynamic> json) {
    final flagsRaw = (json['redFlags'] as List<dynamic>? ?? const []);
    final flags = flagsRaw.map((entry) {
      final map = entry as Map<String, dynamic>;
      return RedFlag(
        id: map['id'] as String? ?? '',
        title: map['title'] as String? ?? '',
        description: map['description'] as String? ?? '',
        severity: RedFlagSeverity.values.firstWhere(
          (value) => value.name == map['severity'],
          orElse: () => RedFlagSeverity.medium,
        ),
        weight: (map['weight'] as num?)?.toInt() ?? 0,
        matchedPhrase: map['matchedPhrase'] as String?,
      );
    }).toList();

    return JobScanResultModel(
      id: json['id'] as String? ?? '',
      jobTitle: json['jobTitle'] as String? ?? '',
      companyName: json['companyName'] as String? ?? '',
      description: json['description'] as String? ?? '',
      riskScore: (json['riskScore'] as num?)?.toInt() ?? 0,
      riskLevel: RiskLevel.values.firstWhere(
        (value) => value.name == json['riskLevel'],
        orElse: () => RiskLevel.low,
      ),
      redFlags: flags,
      scannedAt:
          DateTime.tryParse(json['scannedAt'] as String? ?? '') ??
          DateTime.now(),
      recruiterEmail: json['recruiterEmail'] as String?,
      sourceUrl: json['sourceUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'jobTitle': jobTitle,
      'companyName': companyName,
      'description': description,
      'riskScore': riskScore,
      'riskLevel': riskLevel.name,
      'scannedAt': scannedAt.toIso8601String(),
      'recruiterEmail': recruiterEmail,
      'sourceUrl': sourceUrl,
      'redFlags': redFlags
          .map(
            (flag) => {
              'id': flag.id,
              'title': flag.title,
              'description': flag.description,
              'severity': flag.severity.name,
              'weight': flag.weight,
              'matchedPhrase': flag.matchedPhrase,
            },
          )
          .toList(),
    };
  }
}
