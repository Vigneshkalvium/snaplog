/// App-wide constants
class AppConstants {
  // App Info
  static const String appName = 'SnapLog';
  static const String appVersion = '1.0.0';

  // Notification Settings
  static const int defaultNotificationHour = 9;
  static const int defaultNotificationMinute = 0;
  static const int repeatIntervalMinutes = 30;

  // Photo Settings
  static const int photoQuality = 85; // 0-100
  static const double maxPhotoSizeMB = 5.0;

  // UI Settings
  static const double photoAreaHeight = 520.0;
  static const int weekDays = 7;

  // Storage Keys
  static const String worklogsBoxName = 'worklogs';
  static const String lastUsedDateKey = 'last_used_date';
}
