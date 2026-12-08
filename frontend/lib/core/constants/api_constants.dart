/// Base URL & endpoint paths
/// Jalankan dengan: flutter run --dart-define=BASE_URL=http://192.168.x.x:8000/api/v1
class ApiConstants {
  ApiConstants._();

  /// Default fallback: Android Emulator
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1',
  );

  // Auth
  static const String loginPath = '/auth/token/';
  static const String refreshPath = '/auth/token/refresh/';
  static const String blacklistPath = '/auth/token/blacklist/';

  // Resources
  static const String activitiesPath = '/activities/';
  static const String donationsPath = '/donations/';
  static const String confirmationsPath = '/confirmations/';
  static const String expensesPath = '/expenses/';
  static const String cashTransactionsPath = '/cash-transactions/';
  static const String reportsPublicPath = '/reports/public/';

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
}