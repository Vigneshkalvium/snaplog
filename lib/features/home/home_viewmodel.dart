import 'package:flutter/foundation.dart';
import '../../data/local/hive_service.dart';
import '../../data/models/worklog.dart';
import '../../services/camera_service.dart';
import '../../services/notification_service.dart';
import '../../services/monthly_summary_service.dart';

class HomeViewModel extends ChangeNotifier {
  final HiveService _hiveService = HiveService();
  final CameraService _cameraService = CameraService();
  final NotificationService _notificationService = NotificationService();
  final MonthlySummaryService _summaryService = MonthlySummaryService();

  // State
  WorkLog? _todayWorklog;
  List<WorkLog?> _weeklyStatus = [];
  bool _isLoading = false;
  String? _errorMessage;
  DateTime _selectedDate = DateTime.now();
  bool _justSubmitted = false;

  // Getters
  WorkLog? get todayWorklog => _todayWorklog;
  List<WorkLog?> get weeklyStatus => _weeklyStatus;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  DateTime get selectedDate => _selectedDate;

  bool get hasPhoto => _todayWorklog?.photoPath != null;
  bool get isSubmitted => _todayWorklog?.isSubmitted ?? false;
  String? get photoPath => _todayWorklog?.photoPath;
  bool get isToday => _isSameDay(_selectedDate, DateTime.now());
  bool get isFuture => _selectedDate.isAfter(DateTime.now()) && !isToday;
  bool get isPast => _selectedDate.isBefore(DateTime.now()) && !isToday;
  bool get justSubmitted => _justSubmitted;

  /// Initialize and load today's worklog
  Future<void> initialize() async {
    await loadTodayWorklog();
    await updateWeeklyStatus();
    await _checkAndScheduleNotifications();
    // Check for end-of-cycle summary
    await _summaryService.checkAndGenerateEndOfCycleSummary();
    // Initialize persistent status notification
    await _notificationService.scheduleStatusUpdateAlarms(isSubmitted);
  }

  /// Load today's worklog from Hive
  Future<void> loadTodayWorklog() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _todayWorklog = _hiveService.getTodayWorklog();

      // Update persistent status notification
      await _notificationService.updatePersistentStatusNotification(
        isSubmitted,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to load worklog';
      notifyListeners();
    }
  }

  /// Handle photo capture from camera
  Future<void> handlePhotoCapture() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      // Capture photo using camera service
      final photoPath = await _cameraService.capturePhoto();

      if (photoPath != null) {
        // Save photo path to Hive
        await _hiveService.savePhotoPath(photoPath);

        // Reload today's worklog to get updated data
        await loadTodayWorklog();

        // Update persistent status notification
        await _notificationService.updatePersistentStatusNotification(
          isSubmitted,
        );

        // Schedule repeat reminder if not yet scheduled
        if (!isSubmitted) {
          await _notificationService.scheduleRepeatReminder();
        }
      } else {
        _errorMessage = 'Photo capture cancelled or failed';
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to capture photo';
      notifyListeners();
    }
  }

  /// Handle submit action
  Future<void> handleSubmit() async {
    try {
      if (!hasPhoto) {
        _errorMessage = 'Please capture a photo first';
        notifyListeners();
        return;
      }

      if (isSubmitted) {
        _errorMessage = 'Already submitted for today';
        notifyListeners();
        return;
      }

      // Additional check: verify worklog is for today
      if (_todayWorklog != null && !_todayWorklog!.isToday) {
        _errorMessage = 'Worklog is not for today';
        notifyListeners();
        return;
      }

      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      // Mark as submitted in Hive
      await _hiveService.markSubmitted();

      // Cancel all reminders for today
      await _notificationService.cancelAllReminders();

      // Reload today's worklog
      await loadTodayWorklog();

      // Update weekly status
      await updateWeeklyStatus();

      // Update persistent status to submitted
      await _notificationService.updatePersistentStatusNotification(true);

      // Set flag to trigger success animation
      _justSubmitted = true;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to submit worklog';
      notifyListeners();
    }
  }

  /// Update weekly status from Hive
  Future<void> updateWeeklyStatus() async {
    try {
      _weeklyStatus = _hiveService.getWeeklyStatus();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load weekly status';
      notifyListeners();
    }
  }

  /// Check and schedule notifications if needed
  Future<void> _checkAndScheduleNotifications() async {
    try {
      // If not submitted today, ensure notifications are scheduled
      if (!isSubmitted) {
        final isPending = await _notificationService.isDailyReminderPending();
        if (!isPending) {
          await _notificationService.scheduleDailyReminder();
        }
        // Schedule 6 PM evening check
        await _notificationService.scheduleEveningCheckReminder();
      }
    } catch (e) {
      // Silently fail - notifications are not critical
    }
  }

  /// Reset for new day (call this when detecting new day)
  Future<void> resetForNewDay() async {
    try {
      await _notificationService.resetForNewDay();
      await loadTodayWorklog();
      await updateWeeklyStatus();
      // Reset persistent status notification for new day
      await _notificationService.scheduleStatusUpdateAlarms(isSubmitted);
    } catch (e) {
      _errorMessage = 'Failed to reset for new day';
      notifyListeners();
    }
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Select a specific date to view
  Future<void> selectDate(DateTime date) async {
    _selectedDate = date;
    _justSubmitted = false; // Reset flag when changing dates
    await loadWorklogForSelectedDate();
    await updateWeeklyStatus();
  }

  /// Load worklog for the selected date
  Future<void> loadWorklogForSelectedDate() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _todayWorklog = _hiveService.getWorklogForDate(_selectedDate);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to load worklog';
      notifyListeners();
    }
  }

  /// Navigate to previous day
  Future<void> goToPreviousDay() async {
    final previousDay = _selectedDate.subtract(const Duration(days: 1));
    await selectDate(previousDay);
  }

  /// Navigate to next day
  Future<void> goToNextDay() async {
    final nextDay = _selectedDate.add(const Duration(days: 1));
    final now = DateTime.now();
    // Don't allow navigation beyond today
    if (nextDay.isAfter(now) && !_isSameDay(nextDay, now)) {
      _errorMessage = 'Cannot view future dates';
      notifyListeners();
      return;
    }
    await selectDate(nextDay);
  }

  /// Check if two dates are the same day
  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }
}
