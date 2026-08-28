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

  Future<void> cancelReminder(int id) async {
    await _notifications.cancel(id);
  }

  Future<void> cancelAllReminders() async {
    await _notifications.cancelAll();
  }

  /// Schedule appointment reminders for both the pet owner and vet.
  /// - 1 day before: reminder to the pet owner
  /// - 1 hour before: reminder to the vet
  Future<void> scheduleAppointmentReminders({
    required String appointmentId,
    required DateTime dateTime,
    required String ownerName,
    required String vetName,
  }) async {
    final oneDayBefore = dateTime.subtract(const Duration(days: 1));
    final oneHourBefore = dateTime.subtract(const Duration(hours: 1));

    // Reminder for pet owner (1 day before)
    if (oneDayBefore.isAfter(DateTime.now())) {
      await scheduleReminder(
        id: appointmentId.hashCode.abs(),
        date: oneDayBefore,
        title: 'Upcoming appointment',
        body: 'Your appointment with $vetName is tomorrow at '
            '${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}.',
      );
    }

    // Reminder for vet (1 hour before)
    if (oneHourBefore.isAfter(DateTime.now())) {
      await scheduleReminder(
        id: appointmentId.hashCode.abs() + 1,
        date: oneHourBefore,
        title: 'Appointment starting soon',
        body: 'Appointment with $ownerName starts in 1 hour.',
      );
    }
  }

  /// Cancel scheduled appointment reminders.
  Future<void> cancelAppointmentReminders(String appointmentId) async {
    await cancelReminder(appointmentId.hashCode.abs());
    await cancelReminder(appointmentId.hashCode.abs() + 1);
  }
}
