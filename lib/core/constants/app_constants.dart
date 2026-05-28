/// Hằng số toàn cục của V2 Platform.
class AppConstants {
  AppConstants._();

  // --- Auth ---
  static const int tokenRefreshThresholdSeconds = 300; // 5 phút
  static const int autoLockSeconds = 300; // 5 phút không dùng
  static const int totpDigits = 6;

  // --- Pagination ---
  static const int defaultPageSize = 20;

  // --- Alert ---
  static const int alertPollingIntervalMs = 5000;
  static const int sslWarningDays = 30;
  static const int domainWarningDays = 30;

  // --- AI Chat ---
  static const int aiRateLimitPerHour = 30;
  static const int aiMaxHistoryMessages = 50;

  // --- Task / SLA ---
  static const int slaWarningMinutes = 30; // cảnh báo khi còn < 30 phút

  // --- Storage keys ---
  static const String keyAccessToken = 'access_token';
  static const String keyRefreshToken = 'refresh_token';
  static const String keyUserProfile = 'user_profile';
  static const String keyBiometricEnabled = 'biometric_enabled';
  static const String keyLastActiveAt = 'last_active_at';

  // --- Tier ---
  static const String tierViewer = 'T1';
  static const String tierAnalyst = 'T2';
  static const String tierEngineer = 'T3';
}
