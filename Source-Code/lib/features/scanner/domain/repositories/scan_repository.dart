import '../entities/job_scan_result.dart';

/// Input payload submitted by the user for scam analysis.
class ScanRequest {
  const ScanRequest({
    required this.jobTitle,
    required this.companyName,
    required this.description,
    this.recruiterEmail,
    this.sourceUrl,
    this.strictMode = true,
  });

  final String jobTitle;
  final String companyName;
  final String description;
  final String? recruiterEmail;
  final String? sourceUrl;
  final bool strictMode;
}

/// Abstract contract implemented by the data layer.
abstract interface class ScanRepository {
  Future<JobScanResult> analyzeJobOffer(ScanRequest request);
  Future<List<JobScanResult>> getScanHistory();
  Future<void> saveScanResult(JobScanResult result);
  Future<void> deleteScanResult(String id);
  Future<void> clearHistory();
}
