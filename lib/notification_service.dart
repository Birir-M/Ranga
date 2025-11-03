import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:permission_handler/permission_handler.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  /// Initialize notifications
  static Future<void> initialize() async {
    tz_data.initializeTimeZones();

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
    );

  await _notificationsPlugin.initialize(settings);

  // Request notification permission (Android/iOS)
  await Permission.notification.request();

  }

  /// Schedule a one-time notification for a class
  static Future<void> scheduleClassNotification({
    required int id,
    required String title,
    required String body,
    required DateTime dateTime,
  }) async {
    final scheduled = tz.TZDateTime.from(dateTime, tz.local);

    await _notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'class_channel',
          'Class Notifications',
          channelDescription: 'Notifications for upcoming classes',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
  androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: 'class_$id',
    );
  }

  /// Schedule a daily summary notification
  static Future<void> scheduleDailySummary({
    required int id,
    required String title,
    required String body,
    required DateTime time, // only hour & minute matter
  }) async {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);

    // Schedule at the given time today or tomorrow
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'summary_channel',
          'Daily Summary',
          channelDescription: 'Daily class summary notification',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
  androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time, // ensures daily repeat
      payload: 'summary_$id',
    );
  }

  /// Cancel a notification by its ID
  static Future<void> cancel(int id) async {
    await _notificationsPlugin.cancel(id);
  }

  /// Cancel all notifications
  static Future<void> cancelAll() async {
    await _notificationsPlugin.cancelAll();
  }
}
