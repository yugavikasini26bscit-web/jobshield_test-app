import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../entities/job_scan_result.dart';
import '../repositories/scan_repository.dart';

/// Validates input, runs scam analysis, and persists the resulting scan.
class AnalyzeJobOffer {
  const AnalyzeJobOffer(this._repository);

  final ScanRepository _repository;

  Future<JobScanResult> call(ScanRequest request) async {
    final title = request.jobTitle.trim();
    final company = request.companyName.trim();
    final description = request.description.trim();

    if (title.isEmpty) {
      throw const ValidationException('Please enter a job title.');
    }
    if (company.isEmpty) {
      throw const ValidationException('Please enter a company name.');
    }
    if (description.length < AppConstants.minDescriptionLength) {
      throw const ValidationException(
        'Please paste at least ${AppConstants.minDescriptionLength} characters of the job offer.',
      );
    }

    final result = await _repository.analyzeJobOffer(
      ScanRequest(
        jobTitle: title,
        companyName: company,
        description: description,
        recruiterEmail: request.recruiterEmail?.trim().isEmpty ?? true
            ? null
            : request.recruiterEmail!.trim(),
        sourceUrl: request.sourceUrl?.trim().isEmpty ?? true
            ? null
            : request.sourceUrl!.trim(),
        strictMode: request.strictMode,
      ),
    );
    await _repository.saveScanResult(result);
    return result;
  }
}
