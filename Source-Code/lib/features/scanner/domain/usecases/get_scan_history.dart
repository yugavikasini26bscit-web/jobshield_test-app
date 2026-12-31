import '../entities/job_scan_result.dart';
import '../repositories/scan_repository.dart';

/// Loads locally stored scan history ordered from newest to oldest.
class GetScanHistory {
  const GetScanHistory(this._repository);

  final ScanRepository _repository;

  Future<List<JobScanResult>> call() => _repository.getScanHistory();
}
