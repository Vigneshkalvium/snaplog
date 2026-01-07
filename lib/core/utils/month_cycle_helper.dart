/// Helper for managing monthly cycles (25th to 25th)
class MonthCycleHelper {
  /// Cycle day of month (25th)
  static const int cycleDay = 25;

  /// Get the current month cycle start and end dates
  static MonthCycle getCurrentCycle() {
    final now = DateTime.now();
    return getCycleForDate(now);
  }

  /// Get the month cycle for a specific date
  static MonthCycle getCycleForDate(DateTime date) {
    DateTime start;
    DateTime end;

    if (date.day >= cycleDay) {
      // Current month's 25th to next month's 25th
      start = DateTime(date.year, date.month, cycleDay);
      if (date.month == 12) {
        end = DateTime(date.year + 1, 1, cycleDay);
      } else {
        end = DateTime(date.year, date.month + 1, cycleDay);
      }
    } else {
      // Previous month's 25th to current month's 25th
      if (date.month == 1) {
        start = DateTime(date.year - 1, 12, cycleDay);
      } else {
        start = DateTime(date.year, date.month - 1, cycleDay);
      }
      end = DateTime(date.year, date.month, cycleDay);
    }

    return MonthCycle(start: start, end: end);
  }

  /// Get the previous month cycle
  static MonthCycle getPreviousCycle([DateTime? referenceDate]) {
    final reference = referenceDate ?? DateTime.now();
    final currentCycle = getCycleForDate(reference);

    // Go back one day before current cycle start to get previous cycle
    final previousDate = currentCycle.start.subtract(const Duration(days: 1));
    return getCycleForDate(previousDate);
  }

  /// Get cycles for the last N months (including current)
  static List<MonthCycle> getLastNCycles(int n) {
    final cycles = <MonthCycle>[];
    DateTime referenceDate = DateTime.now();

    for (int i = 0; i < n; i++) {
      final cycle = getCycleForDate(referenceDate);
      cycles.add(cycle);
      // Move to previous cycle
      referenceDate = cycle.start.subtract(const Duration(days: 1));
    }

    return cycles;
  }

  /// Check if today is the last day of the current cycle
  static bool isLastDayOfCycle() {
    final now = DateTime.now();
    final cycle = getCurrentCycle();
    return now.year == cycle.end.year &&
        now.month == cycle.end.month &&
        now.day == cycle.end.day;
  }

  /// Get the number of working days in a cycle (excluding the start date, including end date)
  static int getWorkingDaysInCycle(MonthCycle cycle) {
    return cycle.end.difference(cycle.start).inDays;
  }
}

/// Represents a monthly cycle period
class MonthCycle {
  final DateTime start;
  final DateTime end;

  MonthCycle({required this.start, required this.end});

  /// Get a readable string representation
  String toReadableString() {
    final startStr = '${_monthName(start.month)} ${start.day}';
    final endStr = '${_monthName(end.month)} ${end.day}';

    if (start.year == end.year) {
      return '$startStr - $endStr, ${end.year}';
    } else {
      return '$startStr, ${start.year} - $endStr, ${end.year}';
    }
  }

  String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }

  @override
  String toString() => toReadableString();
}
