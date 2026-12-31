import 'package:flutter/foundation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/job_scan_result.dart';
import '../../domain/repositories/scan_repository.dart';
import '../../domain/usecases/analyze_job_offer.dart';
import '../../domain/usecases/delete_scan_result.dart';
import '../../domain/usecases/get_scan_history.dart';

/// Reactive presentation controller managing job-offer scanning and history.
class ScanController extends ChangeNotifier {
  ScanController({
    required this._analyzeJobOffer,
    required this._getScanHistory,
    required this._deleteScanResult,
  });

  final AnalyzeJobOffer _analyzeJobOffer;
  final GetScanHistory _getScanHistory;
  final DeleteScanResult _deleteScanResult;

  List<JobScanResult> _history = const [];
  bool _isLoading = false;
  bool _isScanning = false;
  String? _errorMessage;

  List<JobScanResult> get history => _history;
  bool get isLoading => _isLoading;
  bool get isScanning => _isScanning;
  String? get errorMessage => _errorMessage;

  int get totalScans => _history.length;
  int get safeCount =>
      _history.where((item) => item.riskLevel == RiskLevel.low).length;
  int get cautionCount =>
      _history.where((item) => item.riskLevel == RiskLevel.medium).length;
  int get flaggedCount =>
      _history.where((item) => item.riskLevel != RiskLevel.low).length;

  int get highRiskCount =>
      _history.where((item) => item.riskLevel == RiskLevel.high).length;

  int get totalRedFlags =>
      _history.fold(0, (sum, item) => sum + item.redFlags.length);

  double get averageRiskScore {
    if (_history.isEmpty) return 0;
    final total = _history.fold<int>(0, (sum, item) => sum + item.riskScore);
    return total / _history.length;
  }

  double get safeRate => _history.isEmpty ? 1.0 : safeCount / _history.length;

  List<JobScanResult> get recentScans => _history.take(4).toList();

  JobScanResult? findById(String id) {
    for (final item in _history) {
      if (item.id == id) return item;
    }
    return null;
  }

  Future<void> loadHistory() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _history = await _getScanHistory();
    } on AppException catch (error) {
      _errorMessage = error.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<JobScanResult?> scanOffer(ScanRequest request) async {
    _isScanning = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final result = await _analyzeJobOffer(request);
      _history = [result, ..._history.where((item) => item.id != result.id)];
      return result;
    } on AppException catch (error) {
      _errorMessage = error.message;
      return null;
    } finally {
      _isScanning = false;
      notifyListeners();
    }
  }

  Future<void> deleteScan(String id) async {
    _errorMessage = null;
    try {
      await _deleteScanResult(id);
      _history = _history.where((item) => item.id != id).toList();
      notifyListeners();
    } on AppException catch (error) {
      _errorMessage = error.message;
      notifyListeners();
    }
  }

  Future<void> clearAllScans() async {
    _errorMessage = null;
    try {
      await _deleteScanResult.clearAll();
      _history = const [];
      notifyListeners();
    } on AppException catch (error) {
      _errorMessage = error.message;
      notifyListeners();
    }
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }
}
