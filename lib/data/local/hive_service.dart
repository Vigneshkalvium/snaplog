import 'package:hive/hive.dart';
import '../models/worklog.dart';
import '../models/monthly_summary.dart';

class HiveService {
  static const String _boxName = 'worklogs';
  static const String _summaryBoxName = 'monthly_summaries';

  // Get the Hive box
  Box<WorkLog> get _box => Hive.box<WorkLog>(_boxName);
  Box<MonthlySummary> get _summaryBox =>
      Hive.box<MonthlySummary>(_summaryBoxName);

  // Get today's worklog
  WorkLog? getTodayWorklog() {
    final today = DateTime.now();
    final dateKey = _getDateKey(today);
    return _box.get(dateKey);
  }

  // Save photo path for today
  Future<void> savePhotoPath(String photoPath) async {
    final today = DateTime.now();
    final dateKey = _getDateKey(today);

    WorkLog? worklog = _box.get(dateKey);

    if (worklog == null) {
      // Create new worklog
      worklog = WorkLog(date: today, photoPath: photoPath, isSubmitted: false);
    } else {
      // Update existing worklog
      worklog.photoPath = photoPath;
    }

    await _box.put(dateKey, worklog);
  }

  // Mark today as submitted
  Future<void> markSubmitted() async {
    final today = DateTime.now();
    final dateKey = _getDateKey(today);

    WorkLog? worklog = _box.get(dateKey);

    if (worklog != null) {
      worklog.isSubmitted = true;
      worklog.submittedAt = DateTime.now();
      await worklog.save();
    }
  }

  // Get weekly submission status (Mon-Sun)
  List<WorkLog?> getWeeklyStatus() {
    final now = DateTime.now();
    final weekday = now.weekday; // 1 = Monday, 7 = Sunday

    // Calculate Monday of current week
    final monday = now.subtract(Duration(days: weekday - 1));

    List<WorkLog?> weeklyLogs = [];

    for (int i = 0; i < 7; i++) {
      final date = monday.add(Duration(days: i));
      final dateKey = _getDateKey(date);
      weeklyLogs.add(_box.get(dateKey));
    }

    return weeklyLogs;
  }

  // Get worklogs for a specific date range
  List<WorkLog> getDateRangeWorklogs(DateTime startDate, DateTime endDate) {
    List<WorkLog> rangeLogs = [];

    for (
      var date = startDate;
      date.isBefore(endDate) || date.isAtSameMomentAs(endDate);
      date = date.add(const Duration(days: 1))
    ) {
      final dateKey = _getDateKey(date);
      final worklog = _box.get(dateKey);
      if (worklog != null) {
        rangeLogs.add(worklog);
      }
    }

    return rangeLogs;
  }

  // Get worklog for a specific date
  WorkLog? getWorklogForDate(DateTime date) {
    final dateKey = _getDateKey(date);
    return _box.get(dateKey);
  }

  // Helper method to generate date key
  String _getDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // Save monthly summary
  Future<void> saveMonthlySummary(MonthlySummary summary) async {
    await _summaryBox.put(summary.summaryKey, summary);
  }

  // Get monthly summary by key
  MonthlySummary? getMonthlySummary(String key) {
    return _summaryBox.get(key);
  }

  // Get all monthly summaries
  List<MonthlySummary> getAllMonthlySummaries() {
    return _summaryBox.values.toList();
  }

  // Get last N monthly summaries (sorted by date, most recent first)
  List<MonthlySummary> getLastNMonthlySummaries(int n) {
    final allSummaries = _summaryBox.values.toList();
    allSummaries.sort((a, b) => b.cycleStart.compareTo(a.cycleStart));
    return allSummaries.take(n).toList();
  }

  // Delete old summaries (keep only last N)
  Future<void> cleanOldSummaries(int keepCount) async {
    final allSummaries = _summaryBox.values.toList();
    if (allSummaries.length <= keepCount) return;

    allSummaries.sort((a, b) => b.cycleStart.compareTo(a.cycleStart));
    final toDelete = allSummaries.skip(keepCount);

    for (var summary in toDelete) {
      await _summaryBox.delete(summary.summaryKey);
    }
  }

  // Clear all data (for testing/debugging)
  Future<void> clearAll() async {
    await _box.clear();
  }
}
