import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:permission_handler/permission_handler.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  // Notification IDs
  static const int dailyReminderId = 1;
  static const int repeatReminderId = 2;
  static const int persistentStatusId = 100;
  static const int eveningCheckId = 3;

  // Default notification time (9:00 AM)
  static const int defaultNotificationHour = 9;
  static const int defaultNotificationMinute = 0;

  // Repeat interval in minutes (every 30 minutes)
  static const int repeatIntervalMinutes = 30;

  // Worklog state times
  static const int notInitiatedStartHour = 3; // 3 AM - Not yet initiated
  static const int liveStartHour = 14; // 2 PM - Worklog is live
  static const int eveningCheckHour = 18; // 6 PM - Evening check
  static const int eveningCheckMinute = 0;

  /// Initialize the notification service
  Future<void> initialize() async {
    // Android initialization settings
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS initialization settings
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(initSettings);

    // Request permissions
    await _requestPermissions();
  }

  /// Request notification permissions
  Future<bool> _requestPermissions() async {
    if (await Permission.notification.isDenied) {
      final status = await Permission.notification.request();
      return status.isGranted;
    }
    return true;
  }

  /// Schedule daily reminder at specified time
  Future<void> scheduleDailyReminder({
    int hour = defaultNotificationHour,
    int minute = defaultNotificationMinute,
  }) async {
    await _notifications.zonedSchedule(
      dailyReminderId,
      'Time to submit your worklog! 📸',
      'Don\'t forget to capture today\'s worklog photo.',
      _nextInstanceOfTime(hour, minute),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminder',
          'Daily Reminder',
          channelDescription: 'Daily reminder to submit worklog',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Schedule 6 PM evening check reminder
  Future<void> scheduleEveningCheckReminder() async {
    await _notifications.zonedSchedule(
      eveningCheckId,
      '⏰ Evening Reminder',
      'Please submit your worklog if you haven\'t done so yet.',
      _nextInstanceOfTime(eveningCheckHour, eveningCheckMinute),
      NotificationDetails(
        android: AndroidNotificationDetails(
          'evening_check',
          'Evening Check',
          channelDescription: 'Daily 6 PM reminder to submit worklog',
          importance: Importance.max,
          priority: Priority.high,
          sound: RawResourceAndroidNotificationSound('notification_sound'),
          playSound: true,
          enableVibration: true,
          timeoutAfter: 15000, // 15 seconds
        ),
        iOS: DarwinNotificationDetails(
          sound: 'notification_sound.aiff',
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Schedule repeat reminder every 30 minutes after 6 PM
  Future<void> scheduleRepeatReminder() async {
    // Schedule first reminder 30 minutes from now
    final scheduledTime = tz.TZDateTime.now(
      tz.local,
    ).add(Duration(minutes: repeatIntervalMinutes));

    await _notifications.zonedSchedule(
      repeatReminderId,
      '🔔 Worklog Reminder',
      'You haven\'t submitted your worklog yet today.',
      scheduledTime,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'repeat_reminder',
          'Repeat Reminder',
          channelDescription: 'Reminder every 30 minutes if not submitted',
          importance: Importance.max,
          priority: Priority.high,
          sound: RawResourceAndroidNotificationSound('notification_sound'),
          playSound: true,
          enableVibration: true,
          timeoutAfter: 15000, // 15 seconds
        ),
        iOS: DarwinNotificationDetails(
          sound: 'notification_sound.aiff',
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Cancel all reminders (called when worklog is submitted)
  Future<void> cancelAllReminders() async {
    await _notifications.cancel(dailyReminderId);
    await _notifications.cancel(repeatReminderId);
    await _notifications.cancel(eveningCheckId);
  }

  /// Cancel only repeat reminders
  Future<void> cancelRepeatReminder() async {
    await _notifications.cancel(repeatReminderId);
  }

  /// Reset notifications for new day
  /// This should be called at midnight or when app detects new day
  Future<void> resetForNewDay() async {
    // Cancel any pending reminders
    await cancelAllReminders();

    // Schedule new daily reminder for today
    await scheduleDailyReminder();

    // Schedule 6 PM evening check
    await scheduleEveningCheckReminder();
  }

  /// Check if daily reminder is pending
  Future<bool> isDailyReminderPending() async {
    final List<PendingNotificationRequest> pendingNotifications =
        await _notifications.pendingNotificationRequests();
    return pendingNotifications.any(
      (notification) => notification.id == dailyReminderId,
    );
  }

  /// Show immediate notification (for testing)
  Future<void> showImmediateNotification({
    required String title,
    required String body,
  }) async {
    await _notifications.show(
      0,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'immediate',
          'Immediate Notifications',
          channelDescription: 'Immediate notification channel',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  /// Show instant notification with custom ID
  Future<void> showInstantNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    await _notifications.show(
      id,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'summary',
          'Monthly Summary',
          channelDescription: 'Monthly cycle summary notifications',
          importance: Importance.max,
          priority: Priority.max,
          showWhen: true,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  /// Helper to calculate next instance of time
  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    // If the scheduled time has already passed today, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }

  /// Get current worklog status based on time and submission
  WorklogStatus _getCurrentStatus(bool isSubmitted) {
    final now = DateTime.now();
    final hour = now.hour;

    if (isSubmitted) {
      return WorklogStatus.submitted;
    } else if (hour >= notInitiatedStartHour && hour < liveStartHour) {
      return WorklogStatus.notInitiated;
    } else {
      return WorklogStatus.liveNotSubmitted;
    }
  }

  /// Update persistent status notification
  Future<void> updatePersistentStatusNotification(bool isSubmitted) async {
    final status = _getCurrentStatus(isSubmitted);

    String title;
    String body;

    switch (status) {
      case WorklogStatus.notInitiated:
        title = '⏰ Worklog Not Yet Initiated';
        body = 'Worklog will be live at 2:00 PM';
        break;
      case WorklogStatus.liveNotSubmitted:
        title = '🔴 Worklog is Live - Not Submitted';
        body = 'Please capture and submit your worklog';
        break;
      case WorklogStatus.submitted:
        title = '✅ Worklog Submitted';
        body = 'Great job! Today\'s worklog has been submitted';
        break;
    }

    await _notifications.show(
      persistentStatusId,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'persistent_status',
          'Worklog Status',
          channelDescription: 'Persistent worklog status notification',
          importance: Importance.low,
          priority: Priority.low,
          ongoing: true, // Makes it persistent and non-dismissible
          autoCancel: false, // Prevents dismissal by user
          showWhen: false,
          playSound: false,
          enableVibration: false,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: false,
          presentBadge: false,
          presentSound: false,
        ),
      ),
    );
  }

  /// Schedule automatic status updates at 3 AM and 2 PM
  Future<void> scheduleStatusUpdateAlarms(bool isSubmitted) async {
    // Update now
    await updatePersistentStatusNotification(isSubmitted);

    // Note: Automatic time-based updates will happen when app is opened
    // Android restrictions prevent silent background updates
  }

  /// Cancel persistent status notification
  Future<void> cancelPersistentStatus() async {
    await _notifications.cancel(persistentStatusId);
  }
}

/// Worklog status enum
enum WorklogStatus { notInitiated, liveNotSubmitted, submitted }
