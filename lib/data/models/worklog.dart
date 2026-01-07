import 'package:hive/hive.dart';

part 'worklog.g.dart';

@HiveType(typeId: 0)
class WorkLog extends HiveObject {
  @HiveField(0)
  DateTime date;

  @HiveField(1)
  String? photoPath;

  @HiveField(2)
  bool isSubmitted;

  @HiveField(3)
  DateTime? submittedAt;

  WorkLog({
    required this.date,
    this.photoPath,
    this.isSubmitted = false,
    this.submittedAt,
  });

  // Helper method to get date without time for comparison
  String get dateKey {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // Check if this worklog is for today
  bool get isToday {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  // Copy with method for immutability
  WorkLog copyWith({
    DateTime? date,
    String? photoPath,
    bool? isSubmitted,
    DateTime? submittedAt,
  }) {
    return WorkLog(
      date: date ?? this.date,
      photoPath: photoPath ?? this.photoPath,
      isSubmitted: isSubmitted ?? this.isSubmitted,
      submittedAt: submittedAt ?? this.submittedAt,
    );
  }
}
