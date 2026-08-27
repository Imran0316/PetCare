import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/notification_service.dart';
import '../../theme/app_theme.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthService>().currentUser?.uid ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: FirestoreService().watchNotifications(userId),
        builder: (context, snapshot) {
          final items = snapshot.data ?? const [];
          if (items.isEmpty) {
            return Center(
              child: Text(
                'You are all caught up.',
                style: AppTheme.sora(color: AppTheme.textLight),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 12),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppTheme.softGreen,
                    child: Icon(
                      Icons.notifications_none,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                  title: Text(item['title'] as String? ?? 'PawfectCare'),
                  subtitle: Text(item['body'] as String? ?? ''),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
