import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _notificationService =
      NotificationService._internal();

  factory NotificationService() {
    return _notificationService;
  }

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init(Function(int) onNotificationTapped) async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
    );

    tz.initializeTimeZones();

    await _requestNotificationPermissions();

    await flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (details) {
        if (details.payload != null) {
          onNotificationTapped(int.parse(details.payload!));
        }
      },
    );
  }

  Future<void> _requestNotificationPermissions() async {
    if (Platform.isAndroid) {
      // Android 13+ requires the POST_NOTIFICATIONS runtime permission.
      final status = await Permission.notification.request();
      if (!status.isGranted) {
        // Permission denied; notifications will not be shown.
        return;
      }
    }

    if (Platform.isIOS) {
      final iosPlugin = flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>();

      await iosPlugin?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
  }

  Future<void> requestExactAlarmPermission() async {
    final status = await Permission.scheduleExactAlarm.request();
    if (!status.isGranted) {
      // On devices where this is required (Android 12+), not granting this
      // may prevent exact scheduled notifications from firing.
      return;
    }
  }

  Future<void> scheduleNotification(
      {required int id,
      required String title,
      required String body,
      required DateTime scheduledTime,
      required String payload}) async {
    // Ensure the scheduled time is in the future (plugin throws otherwise).
    final now = tz.TZDateTime.now(tz.local);
    var targetTime = tz.TZDateTime.from(scheduledTime, tz.local);

    // If the selected time has already passed today (e.g. it's 11:30 and
    // you pick 12:00 AM), treat it as the same time on the *next* day.
    if (!targetTime.isAfter(now)) {
      targetTime = targetTime.add(const Duration(days: 1));
    }

    final diff = targetTime.difference(now);

    // Use a Dart timer to trigger the notification instead of relying on
    // Android's alarm manager. This makes behavior very predictable while
    // the app process is alive (foreground or background).
    Future.delayed(diff, () {
      flutterLocalNotificationsPlugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'todo_alerts',
            'Todo Alerts',
            channelDescription: 'Notifications for your to-do items',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
        payload: payload,
      );
    });
  }

  /// Simple immediate notification helper to verify that notifications work.
  Future<void> showImmediateTestNotification() async {
    await flutterLocalNotificationsPlugin.show(
      id: 0,
      title: 'Test notification',
      body: 'If you see this, notifications are working.',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'todo_alerts',
          'Todo Alerts',
          channelDescription: 'Notifications for your to-do items',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      payload: 'test',
    );
  }

  Future<void> cancelNotification(int id) async {
    await flutterLocalNotificationsPlugin.cancel(id: id);
  }
}