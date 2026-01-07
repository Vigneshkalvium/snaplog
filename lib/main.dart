import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'app.dart';
import 'data/models/worklog.dart';
import 'data/models/monthly_summary.dart';
import 'data/local/hive_service.dart';
import 'services/notification_service.dart';
import 'services/monthly_summary_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize timezone data
  tz.initializeTimeZones();

  // Initialize Hive
  await Hive.initFlutter();

  // Register adapters
  Hive.registerAdapter(WorkLogAdapter());
  Hive.registerAdapter(MonthlySummaryAdapter());

  // Open boxes
  await Hive.openBox<WorkLog>('worklogs');
  await Hive.openBox<MonthlySummary>('monthly_summaries');

  // Initialize notification service
  await NotificationService().initialize();

  // Check for end-of-cycle summary
  await MonthlySummaryService().checkAndGenerateEndOfCycleSummary();

  // Initialize persistent status notification
  final hiveService = HiveService();
  final todayWorklog = hiveService.getTodayWorklog();
  final isSubmitted = todayWorklog?.isSubmitted ?? false;
  await NotificationService().scheduleStatusUpdateAlarms(isSubmitted);

  runApp(const SnapLogApp());
}
