import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/datasources/local_auth_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/providers/auth_controller.dart';
import '../../features/safety_guide/data/repositories/global_search_repository.dart';
import '../../features/safety_guide/data/repositories/learning_modules_repository.dart';
import '../../features/safety_guide/data/repositories/legal_awareness_repository.dart';
import '../../features/safety_guide/data/repositories/quiz_repository.dart';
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
    required this.authRepository,
    required this.scanRepository,
    required this.safetyGuideRepository,
    required this.learningModulesRepository,
    required this.legalAwarenessRepository,
    required this.quizRepository,
    required this.globalSearchRepository,
    required this.authController,
    required this.scanController,
    required this.settingsController,
  });

  final AuthRepository authRepository;
  final ScanRepository scanRepository;
  final SafetyGuideRepository safetyGuideRepository;
  final LearningModulesRepository learningModulesRepository;
  final LegalAwarenessRepository legalAwarenessRepository;
  final QuizRepository quizRepository;
  final GlobalSearchRepository globalSearchRepository;
  final AuthController authController;
  final ScanController scanController;
  final SettingsController settingsController;

  static Future<ServiceLocator> bootstrap() async {
    final prefs = await SharedPreferences.getInstance();
    final authRepository = AuthRepositoryImpl(
      dataSource: LocalAuthDataSource(prefs),
    );
    final scanRepository = ScanRepositoryImpl(
      localDataSource: LocalScanDataSource(prefs),
    );
    const safetyGuideRepository = SafetyGuideRepository();
    const learningModulesRepository = LearningModulesRepository();
    const legalAwarenessRepository = LegalAwarenessRepository();
    const quizRepository = QuizRepository();
    final globalSearchRepository = GlobalSearchRepository(
      learningRepository: learningModulesRepository,
      legalRepository: legalAwarenessRepository,
    );

    final authController = AuthController(repository: authRepository);
    final scanController = ScanController(
      analyzeJobOffer: AnalyzeJobOffer(scanRepository),
      getScanHistory: GetScanHistory(scanRepository),
      deleteScanResult: DeleteScanResult(scanRepository),
    );
    final settingsController = SettingsController(prefs);

    await Future.wait([
      authController.restoreSession(),
      scanController.loadHistory(),
      settingsController.load(),
    ]);

    return ServiceLocator._(
      authRepository: authRepository,
      scanRepository: scanRepository,
      safetyGuideRepository: safetyGuideRepository,
      learningModulesRepository: learningModulesRepository,
      legalAwarenessRepository: legalAwarenessRepository,
      quizRepository: quizRepository,
      globalSearchRepository: globalSearchRepository,
      authController: authController,
      scanController: scanController,
      settingsController: settingsController,
    );
  }
}
