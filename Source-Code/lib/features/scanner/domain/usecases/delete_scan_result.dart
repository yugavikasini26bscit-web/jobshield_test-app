import '../repositories/scan_repository.dart';

/// Deletes a single scan record by its unique identifier.
class DeleteScanResult {
  const DeleteScanResult(this._repository);

  final ScanRepository _repository;

  Future<void> call(String id) => _repository.deleteScanResult(id);

  Future<void> clearAll() => _repository.clearHistory();
}
