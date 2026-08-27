import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';

class NotificationService {
  NotificationService._();

  static final instance = NotificationService._();
  final _notifications = AwesomeNotifications();

  Future<void> initialize() async {
    await _notifications.initialize(null, [
      NotificationChannel(
        channelKey: 'pawfectcare_updates',
        channelName: 'PawfectCare updates',
        channelDescription:
            'Appointments, health reminders, and adoption updates.',
        defaultColor: const Color(0xFF03C03C),
        importance: NotificationImportance.High,
        channelShowBadge: true,
      ),
    ], debug: false);
  }

  Future<bool> requestPermission() =>
      _notifications.requestPermissionToSendNotifications();

  Future<void> show({required String title, required String body}) async {
    await _notifications.createNotification(
      content: NotificationContent(
        id: DateTime.now().millisecondsSinceEpoch.remainder(2147483647),
        channelKey: 'pawfectcare_updates',
        title: title,
        body: body,
        notificationLayout: NotificationLayout.Default,
      ),
    );
  }

  Future<void> scheduleReminder({
    required int id,
    required DateTime date,
    required String title,
    required String body,
  }) async {
    if (date.isBefore(DateTime.now())) return;
    await _notifications.createNotification(
      content: NotificationContent(
        id: id,
        channelKey: 'pawfectcare_updates',
        title: title,
        body: body,
        notificationLayout: NotificationLayout.Default,
      ),
      schedule: NotificationCalendar.fromDate(date: date, repeats: false),
    );
  }
}
