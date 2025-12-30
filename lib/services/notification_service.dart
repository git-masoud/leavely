import 'package:vacationy/models/models.dart';
import 'package:vacationy/utils/constants.dart';
import 'package:vacationy/services/database_service.dart';
import 'package:uuid/uuid.dart';

class NotificationService {
  final DatabaseService _db = DatabaseService();

  NotificationService();

  // Initialize notifications for a user
  Future<void> initialize(String userId) async {
    // No specific initialization needed for raw SQL polling
  }

  // Create a notification
  Future<void> createNotification(NotificationModel notification) async {
    await _db.execute(
      'INSERT INTO notifications (id, user_id, type, title, message, request_id, read, created_at) '
      'VALUES (@id, @userId, @type, @title, @message, @requestId, @read, @createdAt)',
      substitutionValues: {
        'id': const Uuid().v4(),
        'userId': notification.userId,
        'type': notification.type.name,
        'title': notification.title,
        'message': notification.message,
        'requestId': notification.requestId,
        'read': notification.read,
        'createdAt': DateTime.now().toIso8601String(),
      },
    );
  }

  // Get user notifications - Polling Stream
  Stream<List<NotificationModel>> getUserNotifications(String userId) async* {
    while (true) {
      final results = await _db.query(
        'SELECT * FROM notifications WHERE user_id = @userId ORDER BY created_at DESC',
        substitutionValues: {'userId': userId},
      );
      yield results.map((map) => NotificationModel.fromSupabase(map)).toList();
      await Future.delayed(const Duration(seconds: 10));
    }
  }

  // Get unread notification count - Polling Stream
  Stream<int> getUnreadCount(String userId) async* {
    while (true) {
      final results = await _db.single(
        'SELECT COUNT(*) as count FROM notifications WHERE user_id = @userId AND read = FALSE',
        substitutionValues: {'userId': userId},
      );
      yield int.tryParse(results?['count']?.toString() ?? '0') ?? 0;
      await Future.delayed(const Duration(seconds: 10));
    }
  }

  // Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    await _db.execute(
      'UPDATE notifications SET read = TRUE WHERE id = @id',
      substitutionValues: {'id': notificationId},
    );
  }

  // Mark all notifications as read
  Future<void> markAllAsRead(String userId) async {
    await _db.execute(
      'UPDATE notifications SET read = TRUE WHERE user_id = @userId',
      substitutionValues: {'userId': userId},
    );
  }

  // Delete notification
  Future<void> deleteNotification(String notificationId) async {
    await _db.execute(
      'DELETE FROM notifications WHERE id = @id',
      substitutionValues: {'id': notificationId},
    );
  }

  // Helper methods to create specific notifications
  Future<void> notifyRequestSubmitted({
    required String managerId,
    required String userName,
    required String requestId,
  }) async {
    final notification = NotificationModel(
      id: '',
      userId: managerId,
      type: NotificationType.requestSubmitted,
      title: 'New Vacation Request',
      message: '$userName has submitted a new vacation request.',
      requestId: requestId,
      read: false,
      createdAt: DateTime.now(),
    );
    await createNotification(notification);
  }

  Future<void> notifyRequestApproved({
    required String userId,
    required String requestId,
  }) async {
    final notification = NotificationModel(
      id: '',
      userId: userId,
      type: NotificationType.requestApproved,
      title: 'Request Approved',
      message: 'Your vacation request has been approved.',
      requestId: requestId,
      read: false,
      createdAt: DateTime.now(),
    );
    await createNotification(notification);
  }

  Future<void> notifyRequestRejected({
    required String userId,
    required String requestId,
  }) async {
    final notification = NotificationModel(
      id: '',
      userId: userId,
      type: NotificationType.requestRejected,
      title: 'Request Rejected',
      message: 'Your vacation request has been rejected.',
      requestId: requestId,
      read: false,
      createdAt: DateTime.now(),
    );
    await createNotification(notification);
  }
}
