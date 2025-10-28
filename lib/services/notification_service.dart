//lib/services/notification_service.dart
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import '../core/errors/exceptions.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  /// Initialize the notification service
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Initialize timezone
      tz.initializeTimeZones();

      // Android initialization settings
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

      // iOS initialization settings
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      // Initialize plugin
      await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      _isInitialized = true;
    } catch (e) {
      throw NotificationException('Failed to initialize notifications: ${e.toString()}');
    }
  }

  /// Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap - navigate to appropriate screen
    final payload = response.payload;
    if (payload != null) {
      // Parse payload and navigate
      // Example: context.go('/trackers');
    }
  }

  /// Request notification permissions (iOS)
  Future<bool> requestPermissions() async {
    try {
      final result = await _notifications
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
      return result ?? false;
    } catch (e) {
      throw NotificationException.permissionDenied();
    }
  }

  /// Show an immediate notification
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    try {
      const androidDetails = AndroidNotificationDetails(
        'postpartum_channel',
        'Postpartum Care',
        channelDescription: 'Notifications for postpartum care reminders',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notifications.show(id, title, body, details, payload: payload);
    } catch (e) {
      throw NotificationException('Failed to show notification: ${e.toString()}');
    }
  }

  /// Schedule a notification
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String? payload,
  }) async {
    try {
      const androidDetails = AndroidNotificationDetails(
        'postpartum_channel',
        'Postpartum Care',
        channelDescription: 'Notifications for postpartum care reminders',
        importance: Importance.high,
        priority: Priority.high,
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notifications.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(scheduledTime, tz.local),
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: payload,
      );
    } catch (e) {
      throw NotificationException.scheduleFailed();
    }
  }

  /// Schedule feeding reminder
  Future<void> scheduleFeedingReminder({
    required DateTime reminderTime,
    int intervalHours = 3,
  }) async {
    await scheduleNotification(
      id: 1,
      title: 'Feeding Time',
      body: 'Time for baby\'s next feeding',
      scheduledTime: reminderTime,
      payload: 'feeding',
    );
  }

  /// Schedule medicine reminder
  Future<void> scheduleMedicineReminder({
    required String medicineName,
    required DateTime reminderTime,
  }) async {
    await scheduleNotification(
      id: 2,
      title: 'Medicine Reminder',
      body: 'Time to give $medicineName',
      scheduledTime: reminderTime,
      payload: 'medicine',
    );
  }

  /// Schedule vaccine reminder
  Future<void> scheduleVaccineReminder({
    required String vaccineName,
    required DateTime reminderTime,
  }) async {
    await scheduleNotification(
      id: 3,
      title: 'Vaccine Reminder',
      body: 'Upcoming vaccine: $vaccineName',
      scheduledTime: reminderTime,
      payload: 'vaccine',
    );
  }

  /// Schedule appointment reminder
  Future<void> scheduleAppointmentReminder({
    required String appointmentTitle,
    required DateTime reminderTime,
  }) async {
    await scheduleNotification(
      id: 4,
      title: 'Appointment Reminder',
      body: appointmentTitle,
      scheduledTime: reminderTime,
      payload: 'appointment',
    );
  }

  /// Schedule daily reminder at specific time
  Future<void> scheduleDailyReminder({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    try {
      final now = DateTime.now();
      var scheduledDate = DateTime(now.year, now.month, now.day, hour, minute);
      
      // If the time has passed today, schedule for tomorrow
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      const androidDetails = AndroidNotificationDetails(
        'postpartum_channel',
        'Postpartum Care',
        channelDescription: 'Daily reminders for postpartum care',
        importance: Importance.high,
        priority: Priority.high,
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notifications.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(scheduledDate, tz.local),
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time, // Repeat daily
      );
    } catch (e) {
      throw NotificationException.scheduleFailed();
    }
  }

  /// Cancel a specific notification
  Future<void> cancelNotification(int id) async {
    try {
      await _notifications.cancel(id);
    } catch (e) {
      throw NotificationException('Failed to cancel notification: ${e.toString()}');
    }
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    try {
      await _notifications.cancelAll();
    } catch (e) {
      throw NotificationException('Failed to cancel all notifications: ${e.toString()}');
    }
  }

  /// Get pending notifications
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    try {
      return await _notifications.pendingNotificationRequests();
    } catch (e) {
      return [];
    }
  }
}