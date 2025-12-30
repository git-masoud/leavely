import 'package:vacationy/models/models.dart';
import 'package:vacationy/utils/date_utils.dart' as date_utils;
import 'package:vacationy/utils/conflict_detector.dart';
import 'package:vacationy/utils/constants.dart';
import 'package:vacationy/services/database_service.dart';
import 'package:vacationy/services/notification_service.dart';
import 'package:uuid/uuid.dart';

class VacationService {
  final DatabaseService _db = DatabaseService();

  VacationService();

  // Create a new vacation request
  Future<String> createRequest({
    required String userId,
    required String orgId,
    required DateTime startDate,
    required DateTime endDate,
    required VacationType type,
    required String reason,
  }) async {
    final totalDays = date_utils.DateUtils.calculateTotalDays(
      startDate,
      endDate,
    );

    final requestId = const Uuid().v4();
    final now = DateTime.now();

    await _db.execute(
      'INSERT INTO vacation_requests (id, user_id, org_id, start_date, end_date, type, reason, status, total_days, created_at, updated_at) '
      'VALUES (@id, @userId, @orgId, @startDate, @endDate, @type, @reason, @status, @totalDays, @createdAt, @updatedAt)',
      substitutionValues: {
        'id': requestId,
        'userId': userId,
        'orgId': orgId,
        'startDate': startDate.toIso8601String().split('T')[0],
        'endDate': endDate.toIso8601String().split('T')[0],
        'type': type.name,
        'reason': reason,
        'status': VacationStatus.pending.name,
        'totalDays': totalDays,
        'createdAt': now.toIso8601String(),
        'updatedAt': now.toIso8601String(),
      },
    );

    // Notify all managers
    try {
      // Get user name
      final userResponse = await _db.single(
        'SELECT full_name FROM profiles WHERE id = @userId',
        substitutionValues: {'userId': userId},
      );
      final userName = userResponse?['full_name'] ?? 'Employee';

      // Get all managers in the same org
      final managers = await _db.query(
        'SELECT id FROM profiles WHERE org_id = @orgId AND role = @role',
        substitutionValues: {
          'orgId': orgId,
          'role': UserRole.manager.name,
        },
      );

      final notificationService = NotificationService();
      for (final manager in managers) {
        await notificationService.notifyRequestSubmitted(
          managerId: manager['id'],
          userName: userName,
          requestId: requestId,
        );
      }
    } catch (e) {
      print('Error sending notification to managers: $e');
    }

    return requestId;
  }

  // Update existing vacation request
  Future<void> updateRequest(VacationRequest request) async {
    await _db.execute(
      'UPDATE vacation_requests SET start_date = @startDate, end_date = @endDate, type = @type, reason = @reason, updated_at = @updatedAt '
      'WHERE id = @id',
      substitutionValues: {
        'id': request.id,
        'startDate': request.startDate.toIso8601String().split('T')[0],
        'endDate': request.endDate.toIso8601String().split('T')[0],
        'type': request.type.name,
        'reason': request.reason,
        'updatedAt': DateTime.now().toIso8601String(),
      },
    );
  }

  // Delete vacation request
  Future<void> deleteRequest(String requestId) async {
    await _db.execute(
      'DELETE FROM vacation_requests WHERE id = @id',
      substitutionValues: {'id': requestId},
    );
  }

  // Get user's vacation requests - Polling Stream
  Stream<List<VacationRequest>> getUserRequests(String userId) async* {
    while (true) {
      final results = await _db.query(
        'SELECT * FROM vacation_requests WHERE user_id = @userId ORDER BY created_at DESC',
        substitutionValues: {'userId': userId},
      );
      yield results.map((map) => VacationRequest.fromSupabase(map)).toList();
      await Future.delayed(const Duration(seconds: 10));
    }
  }

  // Get all pending requests (for managers) - Polling Stream
  Stream<List<VacationRequest>> getPendingRequests(String orgId) async* {
    while (true) {
      final results = await _db.query(
        'SELECT * FROM vacation_requests WHERE org_id = @orgId AND status = @status ORDER BY created_at ASC',
        substitutionValues: {
          'orgId': orgId,
          'status': VacationStatus.pending.name,
        },
      );
      yield results.map((map) => VacationRequest.fromSupabase(map)).toList();
      await Future.delayed(const Duration(seconds: 10));
    }
  }

  // Get all requests (for managers) - Polling Stream
  Stream<List<VacationRequest>> getAllRequests(String orgId) async* {
    while (true) {
      final results = await _db.query(
        'SELECT * FROM vacation_requests WHERE org_id = @orgId ORDER BY created_at DESC',
        substitutionValues: {'orgId': orgId},
      );
      yield results.map((map) => VacationRequest.fromSupabase(map)).toList();
      await Future.delayed(const Duration(seconds: 10));
    }
  }

  // Approve vacation request
  Future<void> approveRequest(
    String requestId,
    String managerId, {
    String? notes,
  }) async {
    final request = await _getRequest(requestId);
    
    // Update user's remaining days
    final user = await _getUser(request.userId);
    final newRemainingDays = user.remainingDays - request.totalDays;

    await _db.execute(
      'UPDATE vacation_requests SET status = @status, reviewed_by = @reviewedBy, reviewed_at = @reviewedAt, review_notes = @notes, updated_at = @updatedAt '
      'WHERE id = @id',
      substitutionValues: {
        'id': requestId,
        'status': VacationStatus.approved.name,
        'reviewedBy': managerId,
        'reviewedAt': DateTime.now().toIso8601String(),
        'notes': notes,
        'updatedAt': DateTime.now().toIso8601String(),
      },
    );

    await _db.execute(
      'UPDATE profiles SET remaining_days = @remDays, updated_at = @updatedAt WHERE id = @id',
      substitutionValues: {
        'id': request.userId,
        'remDays': newRemainingDays,
        'updatedAt': DateTime.now().toIso8601String(),
      },
    );

    // Send notification
    try {
      final notificationService = NotificationService();
      await notificationService.notifyRequestApproved(
        userId: request.userId,
        requestId: requestId,
      );
    } catch (e) {
      print('Error sending notification: $e');
    }
  }

  // Reject vacation request
  Future<void> rejectRequest(
    String requestId,
    String managerId, {
    String? notes,
  }) async {
    await _db.execute(
      'UPDATE vacation_requests SET status = @status, reviewed_by = @reviewedBy, reviewed_at = @reviewedAt, review_notes = @notes, updated_at = @updatedAt '
      'WHERE id = @id',
      substitutionValues: {
        'id': requestId,
        'status': VacationStatus.rejected.name,
        'reviewedBy': managerId,
        'reviewedAt': DateTime.now().toIso8601String(),
        'notes': notes,
        'updatedAt': DateTime.now().toIso8601String(),
      },
    );

    // Send notification
    try {
      final request = await _getRequest(requestId);
      final notificationService = NotificationService();
      await notificationService.notifyRequestRejected(
        userId: request.userId,
        requestId: requestId,
      );
    } catch (e) {
      print('Error sending notification: $e');
    }
  }

  // Cancel vacation request
  Future<void> cancelRequest(String requestId, String userId) async {
    final request = await _getRequest(requestId);

    // If request was approved, return the days to user
    if (request.status == VacationStatus.approved) {
      final user = await _getUser(userId);
      final newRemainingDays = user.remainingDays + request.totalDays;

      await _db.execute(
        'UPDATE vacation_requests SET status = @status, updated_at = @updatedAt WHERE id = @id',
        substitutionValues: {
          'id': requestId,
          'status': VacationStatus.cancelled.name,
          'updatedAt': DateTime.now().toIso8601String(),
        },
      );

      await _db.execute(
        'UPDATE profiles SET remaining_days = @remDays, updated_at = @updatedAt WHERE id = @id',
        substitutionValues: {
          'id': userId,
          'remDays': newRemainingDays,
          'updatedAt': DateTime.now().toIso8601String(),
        },
      );
    } else {
      await _db.execute(
        'UPDATE vacation_requests SET status = @status, updated_at = @updatedAt WHERE id = @id',
        substitutionValues: {
          'id': requestId,
          'status': VacationStatus.cancelled.name,
          'updatedAt': DateTime.now().toIso8601String(),
        },
      );
    }
  }

  // Check for conflicts
  Future<ValidationResult> validateRequest({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
    String? excludeRequestId,
  }) async {
    // Get user's existing requests
    final results = await _db.query(
      'SELECT * FROM vacation_requests WHERE user_id = @userId',
      substitutionValues: {'userId': userId},
    );

    final existingRequests = results.map((map) => VacationRequest.fromSupabase(map)).toList();

    // Get user data
    final user = await _getUser(userId);

    final totalDays = date_utils.DateUtils.calculateTotalDays(
      startDate,
      endDate,
    );

    return ConflictDetector.validateRequest(
      startDate: startDate,
      endDate: endDate,
      totalDays: totalDays,
      availableDays: user.remainingDays,
      existingRequests: existingRequests,
      excludeRequestId: excludeRequestId,
    );
  }

  // Get upcoming vacations for a user
  Future<List<VacationRequest>> getUpcomingVacations(String userId) async {
    final now = DateTime.now();
    
    final results = await _db.query(
      'SELECT * FROM vacation_requests WHERE user_id = @userId AND status = @status AND start_date >= @now ORDER BY start_date ASC LIMIT 5',
      substitutionValues: {
        'userId': userId,
        'status': VacationStatus.approved.name,
        'now': now.toIso8601String().split('T')[0],
      },
    );

    return results.map((map) => VacationRequest.fromSupabase(map)).toList();
  }

  // Helper methods
  Future<VacationRequest> _getRequest(String requestId) async {
    final response = await _db.single(
      'SELECT * FROM vacation_requests WHERE id = @id',
      substitutionValues: {'id': requestId},
    );
    if (response == null) throw Exception('Request not found');
    return VacationRequest.fromSupabase(response);
  }

  Future<UserModel> _getUser(String userId) async {
    final response = await _db.single(
      'SELECT * FROM profiles WHERE id = @id',
      substitutionValues: {'id': userId},
    );
    if (response == null) throw Exception('User not found');
    return UserModel.fromSupabase(response);
  }
}
