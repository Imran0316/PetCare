import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'notification_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await NotificationService.instance.initialize();
  final title = message.notification?.title;
  final body = message.notification?.body;
  if (title != null && body != null) {
    await NotificationService.instance.show(title: title, body: body);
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
        final title = message.notification?.title;
        final body = message.notification?.body;
        if (title != null && body != null) {
          await NotificationService.instance.show(title: title, body: body);
        }
      });
    } catch (_) {
      // Messaging may require platform configuration such as a web VAPID key.
    }
  }

  Future<void> registerCurrentToken() async {
    try {
      await _saveToken(await FirebaseMessaging.instance.getToken());
    } catch (_) {
      // Token registration may be unavailable until platform setup is complete.
    }
  }

  Future<void> _saveToken(String? token) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || token == null || token.isEmpty) return;
    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'fcmToken': token,
    }, SetOptions(merge: true));
  }
}
