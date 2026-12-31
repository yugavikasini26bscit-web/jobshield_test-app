import '../../domain/entities/job_scan_result.dart';
import '../../domain/repositories/scan_repository.dart';
import '../datasources/heuristic_scam_analyzer.dart';
import '../datasources/local_scan_datasource.dart';
import '../models/job_scan_result_model.dart';

/// Concrete [ScanRepository] combining heuristic analysis with local storage.
class ScanRepositoryImpl implements ScanRepository {
  ScanRepositoryImpl({
    required this._localDataSource,
    this._analyzer = const HeuristicScamAnalyzer(),
  });

  final LocalScanDataSource _localDataSource;
  final HeuristicScamAnalyzer _analyzer;

  @override
  Future<JobScanResult> analyzeJobOffer(ScanRequest request) async {
    return _analyzer.analyze(request);
  }

  @override
  Future<List<JobScanResult>> getScanHistory() => _localDataSource.loadAll();

  @override
  Future<void> saveScanResult(JobScanResult result) async {
    final existing = await _localDataSource.loadAll();
    final updated = [
      JobScanResultModel.fromEntity(result),
      ...existing.where((item) => item.id != result.id),
    ];
    await _localDataSource.saveAll(updated);
  }

  @override
  Future<void> deleteScanResult(String id) async {
    final existing = await _localDataSource.loadAll();
    final updated = existing.where((item) => item.id != id).toList();
    await _localDataSource.saveAll(updated);
  }

  @override
  Future<void> clearHistory() => _localDataSource.saveAll(const []);
}
