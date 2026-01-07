import '../data/local/hive_service.dart';
import '../data/models/monthly_summary.dart';
import '../core/utils/month_cycle_helper.dart';
import 'notification_service.dart';

/// Service for managing monthly cycle summaries
class MonthlySummaryService {
  final HiveService _hiveService = HiveService();
  final NotificationService _notificationService = NotificationService();

  /// Generate summary for a specific cycle
  Future<MonthlySummary> generateSummary(MonthCycle cycle) async {
    final worklogs = _hiveService.getDateRangeWorklogs(
      cycle.start.add(const Duration(days: 1)), // Exclude start date (25th)
      cycle.end,
    );

    final totalDays = MonthCycleHelper.getWorkingDaysInCycle(cycle);
    final submittedDays = worklogs.where((log) => log.isSubmitted).length;
    final missedDays = totalDays - submittedDays;

    final summary = MonthlySummary(
      cycleStart: cycle.start,
      cycleEnd: cycle.end,
      totalDays: totalDays,
      submittedDays: submittedDays,
      missedDays: missedDays,
      createdAt: DateTime.now(),
    );

    await _hiveService.saveMonthlySummary(summary);
    return summary;
  }

  /// Check if we should generate end-of-cycle summary and notify
  Future<void> checkAndGenerateEndOfCycleSummary() async {
    if (!MonthCycleHelper.isLastDayOfCycle()) {
      return;
    }

    final currentCycle = MonthCycleHelper.getCurrentCycle();
    final existingSummary = _hiveService.getMonthlySummary(
      '${currentCycle.start.year}-${currentCycle.start.month.toString().padLeft(2, '0')}-${currentCycle.start.day.toString().padLeft(2, '0')}',
    );

    // Only generate if not already generated
    if (existingSummary == null) {
      final summary = await generateSummary(currentCycle);
      await _sendEndOfCycleNotification(summary);

      // Clean up old summaries (keep last 2 months)
      await _hiveService.cleanOldSummaries(2);
    }
  }

  /// Send notification for end of cycle summary
  Future<void> _sendEndOfCycleNotification(MonthlySummary summary) async {
    final title =
        '📊 Monthly Summary - ${summary.cycleStart.month}/${summary.cycleStart.year}';
    final body =
        'Submitted: ${summary.submittedDays}/${summary.totalDays} days | '
        'Missed: ${summary.missedDays} days | '
        'Rate: ${summary.submissionRate.toStringAsFixed(1)}%';

    await _notificationService.showInstantNotification(
      id: 999,
      title: title,
      body: body,
    );
  }

  /// Get summaries for the last N months
  List<MonthlySummary> getLastNMonthsSummaries(int n) {
    return _hiveService.getLastNMonthlySummaries(n);
  }

  /// Manually generate summary for previous cycle (for testing)
  Future<MonthlySummary> generatePreviousCycleSummary() async {
    final previousCycle = MonthCycleHelper.getPreviousCycle();
    return await generateSummary(previousCycle);
  }
}
