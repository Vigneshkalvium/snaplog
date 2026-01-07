import 'package:shared_preferences/shared_preferences.dart';

class DateHelper {
  static const String _lastUsedDateKey = 'last_used_date';

  /// Check if today is a new day compared to last app usage
  static Future<bool> isNewDay() async {
    final prefs = await SharedPreferences.getInstance();
    final lastDateStr = prefs.getString(_lastUsedDateKey);

    if (lastDateStr == null) {
      return true;
    }

    final today = _getDateKey(DateTime.now());
    return today != lastDateStr;
  }

  /// Save today's date as last used date
  static Future<void> saveToday() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _getDateKey(DateTime.now());
    await prefs.setString(_lastUsedDateKey, today);
  }

  /// Get date key in YYYY-MM-DD format
  static String _getDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Get today's date key
  static String getTodayKey() {
    return _getDateKey(DateTime.now());
  }
}
