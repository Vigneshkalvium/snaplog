import 'package:hive/hive.dart';

part 'monthly_summary.g.dart';

/// Monthly summary statistics for a cycle (25th to 25th)
@HiveType(typeId: 1)
class MonthlySummary extends HiveObject {
  @HiveField(0)
  final DateTime cycleStart;

  @HiveField(1)
  final DateTime cycleEnd;

  @HiveField(2)
  final int totalDays;

  @HiveField(3)
  final int submittedDays;

  @HiveField(4)
  final int missedDays;

  @HiveField(5)
  final DateTime createdAt;

  MonthlySummary({
    required this.cycleStart,
    required this.cycleEnd,
    required this.totalDays,
    required this.submittedDays,
    required this.missedDays,
    required this.createdAt,
  });

  /// Unique key for this summary (format: YYYY-MM-DD)
  String get summaryKey =>
      '${cycleStart.year}-${cycleStart.month.toString().padLeft(2, '0')}-${cycleStart.day.toString().padLeft(2, '0')}';

  /// Get submission rate as percentage
  double get submissionRate =>
      totalDays > 0 ? (submittedDays / totalDays) * 100 : 0;

  @override
  String toString() {
    return 'MonthlySummary(${cycleStart.toString().split(' ')[0]} to ${cycleEnd.toString().split(' ')[0]}: $submittedDays/$totalDays submitted, $missedDays missed)';
  }
}
