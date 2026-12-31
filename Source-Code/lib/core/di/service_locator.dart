import 'package:shared_preferences/shared_preferences.dart';

import '../../features/safety_guide/data/repositories/safety_guide_repository.dart';
import '../../features/safety_guide/presentation/providers/settings_controller.dart';
import '../../features/scanner/data/datasources/local_scan_datasource.dart';
import '../../features/scanner/data/repositories/scan_repository_impl.dart';
import '../../features/scanner/domain/repositories/scan_repository.dart';
import '../../features/scanner/domain/usecases/analyze_job_offer.dart';
import '../../features/scanner/domain/usecases/delete_scan_result.dart';
import '../../features/scanner/domain/usecases/get_scan_history.dart';
import '../../features/scanner/presentation/providers/scan_controller.dart';

/// Lightweight composition root wiring repositories, use cases, and controllers.
class ServiceLocator {
  ServiceLocator._({
    required this.scanRepository,
    required this.safetyGuideRepository,
    required this.scanController,
    required this.settingsController,
  });

  final ScanRepository scanRepository;
  final SafetyGuideRepository safetyGuideRepository;
  final ScanController scanController;
  final SettingsController settingsController;

  static Future<ServiceLocator> bootstrap() async {
    final prefs = await SharedPreferences.getInstance();
    final localScanDataSource = LocalScanDataSource(prefs);
    final scanRepository = ScanRepositoryImpl(
      localDataSource: localScanDataSource,
    );
    const safetyGuideRepository = SafetyGuideRepository();

    final scanController = ScanController(
      analyzeJobOffer: AnalyzeJobOffer(scanRepository),
      getScanHistory: GetScanHistory(scanRepository),
      deleteScanResult: DeleteScanResult(scanRepository),
    );
    final settingsController = SettingsController(prefs);

    await Future.wait([
      scanController.loadHistory(),
      settingsController.load(),
    ]);

    return ServiceLocator._(
      scanRepository: scanRepository,
      safetyGuideRepository: safetyGuideRepository,
      scanController: scanController,
      settingsController: settingsController,
    );
  }
}
