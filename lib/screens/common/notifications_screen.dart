import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vacationy/models/models.dart';
import 'package:vacationy/utils/constants.dart';
import 'package:vacationy/providers/auth_provider.dart';
import 'package:vacationy/services/notification_service.dart';
import 'package:vacationy/utils/date_utils.dart' as app_date_utils;
import 'package:vacationy/providers/locale_provider.dart';
import 'package:vacationy/l10n/app_localizations.dart';
import 'package:vacationy/utils/localization_utils.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final notificationService = NotificationService();
    final theme = Theme.of(context);
    final localeProvider = Provider.of<LocaleProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.notifications),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            tooltip: AppLocalizations.of(context)!.markAllAsRead,
            onPressed: () async {
              await notificationService.markAllAsRead(authProvider.firebaseUser!.id);
            },
          ),
        ],
      ),
      body: StreamBuilder<List<NotificationModel>>(
        stream: notificationService.getUserNotifications(authProvider.firebaseUser!.id),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_off_outlined,
                    size: 64,
                    color: theme.colorScheme.onSurface.withOpacity(0.3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppLocalizations.of(context)!.noNotifications,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            );
          }

          final notifications = snapshot.data!;

          return ListView.builder(
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final notification = notifications[index];
              return Dismissible(
                key: Key(notification.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 16),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (direction) {
                  notificationService.deleteNotification(notification.id);
                },
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: notification.read
                        ? theme.colorScheme.surfaceContainerHighest
                        : theme.colorScheme.primaryContainer,
                    child: Icon(
                      _getIconForType(notification.type),
                      color: notification.read
                          ? theme.colorScheme.onSurfaceVariant
                          : theme.colorScheme.primary,
                    ),
                  ),
                  title: Text(
                    LocalizationUtils.getNotificationTitle(AppLocalizations.of(context)!, notification),
                    style: TextStyle(
                      fontWeight: notification.read ? FontWeight.normal : FontWeight.bold,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(LocalizationUtils.getNotificationMessage(AppLocalizations.of(context)!, notification)),
                      const SizedBox(height: 4),
                      Text(
                        app_date_utils.DateUtils.formatDateTime(
                          notification.createdAt,
                          localeProvider.locale.languageCode,
                        ),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                  onTap: () {
                    if (!notification.read) {
                      notificationService.markAsRead(notification.id);
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  IconData _getIconForType(NotificationType type) {
    switch (type) {
      case NotificationType.requestSubmitted:
        return Icons.assignment_turned_in;
      case NotificationType.requestApproved:
        return Icons.check_circle;
      case NotificationType.requestRejected:
        return Icons.cancel;
      case NotificationType.general:
        return Icons.notifications;
    }
  }
}
