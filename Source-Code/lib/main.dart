import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/di/service_locator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final serviceLocator = await ServiceLocator.bootstrap();
  runApp(JobShieldApp(serviceLocator: serviceLocator));
}
