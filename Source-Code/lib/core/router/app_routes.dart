/// Typed route names and paths for GoRouter navigation.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/';
  static const String scan = '/scan';
  static const String scanResult = '/scan/result/:id';
  static const String checker = '/checker';
  static const String history = '/history';
  static const String guide = '/guide';
  static const String learn = '/learn';
  static const String moduleDetail = '/learn/:id';
  static const String quiz = '/quiz';
  static const String progress = '/progress';
  static const String search = '/search';
  static const String legalAwareness = '/legal-awareness';
  static const String settings = '/settings';

  static String scanResultPath(String id) => '/scan/result/$id';
  static String checkerPath(String tab) => '/checker?tab=$tab';
  static String moduleDetailPath(String id) => '/learn/$id';
}
