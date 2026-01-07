import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:snaplog/data/local/hive_service.dart';
import 'package:snaplog/data/models/worklog.dart';

void main() {
  group('State Persistence Tests', () {
    late HiveService hiveService;

    setUpAll(() async {
      // Initialize Hive for testing (in-memory)
      Hive.init('test_hive');
      Hive.registerAdapter(WorkLogAdapter());
    });

    setUp(() async {
      await Hive.openBox<WorkLog>('worklogs');
      hiveService = HiveService();
      await hiveService.clearAll();
    });

    tearDown(() async {
      await hiveService.clearAll();
      await Hive.box<WorkLog>('worklogs').close();
    });

    test('App restart retains submitted state', () async {
      // Simulate first session - capture and submit
      await hiveService.savePhotoPath('/test/path/photo.jpg');
      await hiveService.markSubmitted();

      // Verify submitted
      final worklog1 = hiveService.getTodayWorklog();
      expect(worklog1, isNotNull);
      expect(worklog1!.isSubmitted, true);
      expect(worklog1.photoPath, '/test/path/photo.jpg');

      // Simulate app restart - create new service instance
      final newHiveService = HiveService();

      // Verify state persists
      final worklog2 = newHiveService.getTodayWorklog();
      expect(worklog2, isNotNull);
      expect(worklog2!.isSubmitted, true);
      expect(worklog2.photoPath, '/test/path/photo.jpg');
    });

    test('Prevent duplicate submission per day', () async {
      // First submission
      await hiveService.savePhotoPath('/test/path/photo.jpg');
      await hiveService.markSubmitted();

      final worklog1 = hiveService.getTodayWorklog();
      expect(worklog1!.isSubmitted, true);

      // Try to submit again - should not change anything
      await hiveService.markSubmitted();

      final worklog2 = hiveService.getTodayWorklog();
      expect(worklog2!.isSubmitted, true);
      expect(worklog2.submittedAt, equals(worklog1.submittedAt));
    });

    test('New day creates fresh state', () async {
      // Submit for today
      await hiveService.savePhotoPath('/test/path/photo.jpg');
      await hiveService.markSubmitted();

      // Verify submitted
      final todayWorklog = hiveService.getTodayWorklog();
      expect(todayWorklog!.isSubmitted, true);

      // Clear to simulate new day
      await hiveService.clearAll();

      // Verify fresh state
      final newDayWorklog = hiveService.getTodayWorklog();
      expect(newDayWorklog, isNull);
    });

    test('Weekly status shows correct submission history', () async {
      // Submit for today
      await hiveService.savePhotoPath('/test/path/photo.jpg');
      await hiveService.markSubmitted();

      // Get weekly status
      final weeklyStatus = hiveService.getWeeklyStatus();
      expect(weeklyStatus.length, 7);

      // Find today's entry
      final now = DateTime.now();
      final weekday = now.weekday; // 1 = Monday
      final todayIndex = weekday - 1; // 0-indexed

      expect(weeklyStatus[todayIndex], isNotNull);
      expect(weeklyStatus[todayIndex]!.isSubmitted, true);
    });

    test('Photo path persists correctly', () async {
      const testPath = '/test/path/worklog_12345.jpg';

      // Save photo
      await hiveService.savePhotoPath(testPath);

      // Verify saved
      final worklog1 = hiveService.getTodayWorklog();
      expect(worklog1!.photoPath, testPath);
      expect(worklog1.isSubmitted, false);

      // Simulate restart
      final newService = HiveService();
      final worklog2 = newService.getTodayWorklog();
      expect(worklog2!.photoPath, testPath);
    });
  });
}
