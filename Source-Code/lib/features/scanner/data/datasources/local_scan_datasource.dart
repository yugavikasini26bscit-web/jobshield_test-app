import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/errors/app_exception.dart';
import '../models/job_scan_result_model.dart';

/// Persists scan history locally as JSON inside [SharedPreferences].
class LocalScanDataSource {
  LocalScanDataSource(this._prefs);

  final SharedPreferences _prefs;

  Future<List<JobScanResultModel>> loadAll() async {
    try {
      final raw = _prefs.getString(StorageKeys.scanHistory);
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map(
            (entry) =>
                JobScanResultModel.fromJson(entry as Map<String, dynamic>),
          )
          .toList()
        ..sort((a, b) => b.scannedAt.compareTo(a.scannedAt));
    } catch (error) {
      throw StorageException('Could not read saved scans.', cause: error);
    }
  }

  Future<void> saveAll(List<JobScanResultModel> items) async {
    try {
      final trimmed = items.take(AppConstants.maxSavedScans).toList();
      final encoded = jsonEncode(trimmed.map((e) => e.toJson()).toList());
      await _prefs.setString(StorageKeys.scanHistory, encoded);
    } catch (error) {
      throw StorageException('Could not save scan history.', cause: error);
    }
  }
}
