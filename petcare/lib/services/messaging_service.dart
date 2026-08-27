import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'notification_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await NotificationService.instance.initialize();
    final title = message.notification?.title;
    final body = message.notification?.body;
    if (title != null && body != null) {
      await NotificationService.instance.show(title: title, body: body);
    }
  } catch (e, stack) {
    developer.log(
      'Background message handler error',
      name: 'MessagingService',
      error: e,
      stackTrace: stack,
    );
  }
}

class MessagingService {
  MessagingService._();

  static final instance = MessagingService._();

  Future<void> initialize() async {
    try {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);

      await registerCurrentToken();
      messaging.onTokenRefresh.listen(_saveToken);

      FirebaseMessaging.onMessage.listen((message) async {
        try {
          final title = message.notification?.title;
          final body = message.notification?.body;
          if (title != null && body != null) {
            await NotificationService.instance.show(title: title, body: body);
          }
        } catch (e, stack) {
          developer.log(
            'Foreground message handling error',
            name: 'MessagingService',
            error: e,
            stackTrace: stack,
          );
        }
      });
    } catch (e, stack) {
      developer.log(
        'Messaging initialization error — messaging may require platform configuration such as a web VAPID key',
        name: 'MessagingService',
        error: e,
        stackTrace: stack,
      );
    }
  }

  Future<void> registerCurrentToken() async {
    try {
      await _saveToken(await FirebaseMessaging.instance.getToken());
    } catch (e, stack) {
      developer.log(
        'Token registration unavailable',
        name: 'MessagingService',
        error: e,
        stackTrace: stack,
      );
    }
  }

  Future<void> _saveToken(String? token) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || token == null || token.isEmpty) return;
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'fcmToken': token,
      }, SetOptions(merge: true));
    } catch (e, stack) {
      developer.log(
        'Failed to save FCM token',
        name: 'MessagingService',
        error: e,
        stackTrace: stack,
      );
    }
  }
}
