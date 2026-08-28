import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () async {
              // Mark all as read
              final items = await firestore.watchNotificationsForUser(userId).first;
              for (final item in items) {
                if (!item.isRead) {
                  await firestore.markNotificationAsRead(item.id);
                }
              }
            },
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: StreamBuilder<List<dynamic>>(
        stream: firestore.watchNotificationsForUser(userId),
        builder: (context, snapshot) {
          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryLight.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.notifications_none,
                      size: 56,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'You are all caught up.',
                    style: AppTheme.sora(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'New notifications will appear here.',
                    style: AppTheme.sora(color: AppTheme.textLight),
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 12),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final isRead = item.isRead as bool? ?? false;
              return Card(
                color: isRead ? null : AppTheme.primaryLight.withValues(alpha: 0.05),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isRead
                        ? AppTheme.cardDark
                        : AppTheme.primaryLight.withValues(alpha: 0.15),
                    child: Icon(
                      isRead
                          ? Icons.notifications_none
                          : Icons.notifications_active,
                      color: isRead ? Colors.white70 : AppTheme.primaryDark,
                    ),
                  ),
                  title: Text(
                    item.title as String? ?? 'PawfectCare',
                    style: AppTheme.sora(
                      fontWeight: isRead ? FontWeight.normal : FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(item.body as String? ?? ''),
                  trailing: !isRead
                      ? IconButton(
                          icon: const Icon(Icons.mark_email_read, size: 20),
                          tooltip: 'Mark as read',
                          onPressed: () async {
                            await firestore.markNotificationAsRead(item.id);
                          },
                        )
                      : null,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
