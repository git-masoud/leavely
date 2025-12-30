import 'package:vacationy/models/models.dart';
import 'package:vacationy/services/database_service.dart';
import 'package:uuid/uuid.dart';
import 'dart:convert';

class LoggingService {
  final DatabaseService _db = DatabaseService();

  LoggingService();

  // Log an error
  Future<void> logError(
    String message, {
    String? errorCode,
    dynamic exception,
    StackTrace? stackTrace,
    Map<String, dynamic>? metadata,
  }) async {
    final logEntry = LogModel(
      id: '',
      level: 'error',
      message: message,
      errorCode: errorCode,
      stackTrace: stackTrace?.toString() ?? exception?.toString(),
      metadata: metadata ?? {},
      createdAt: DateTime.now(),
    );

    await _insertLog(logEntry);
  }

  // Log info
  Future<void> logInfo(
    String message, {
    Map<String, dynamic>? metadata,
  }) async {
    final logEntry = LogModel(
      id: '',
      level: 'info',
      message: message,
      metadata: metadata ?? {},
      createdAt: DateTime.now(),
    );

    await _insertLog(logEntry);
  }

  // Log warning
  Future<void> logWarning(
    String message, {
    Map<String, dynamic>? metadata,
  }) async {
    final logEntry = LogModel(
      id: '',
      level: 'warning',
      message: message,
      metadata: metadata ?? {},
      createdAt: DateTime.now(),
    );

    await _insertLog(logEntry);
  }

  Future<void> _insertLog(LogModel logEntry) async {
    try {
      await _db.execute(
        'INSERT INTO logs (id, level, message, error_code, stack_trace, user_id, org_id, metadata, created_at) '
        'VALUES (@id, @level, @message, @errorCode, @stackTrace, @userId, @orgId, @metadata, @createdAt)',
        substitutionValues: {
          'id': const Uuid().v4(),
          'level': logEntry.level,
          'message': logEntry.message,
          'errorCode': logEntry.errorCode,
          'stackTrace': logEntry.stackTrace,
          'userId': logEntry.userId,
          'orgId': logEntry.orgId,
          'metadata': jsonEncode(logEntry.metadata),
          'createdAt': logEntry.createdAt,
        },
      ).timeout(const Duration(seconds: 5));
    } catch (e) {
      // Fail silently for logging into DB but print to console
      print('CRITICAL: Failed to log to database: $e');
    }
  }

  // Get logs (for Super Admin) - Polling Stream
  Stream<List<LogModel>> getLogs({int limit = 100}) async* {
    while (true) {
      final results = await _db.query(
        'SELECT * FROM logs ORDER BY created_at DESC LIMIT @limit',
        substitutionValues: {'limit': limit},
      );
      yield results.map((map) => LogModel.fromSupabase(map)).toList();
      await Future.delayed(const Duration(seconds: 15));
    }
  }

  // Clear old logs
  Future<void> clearOldLogs(DateTime before) async {
    await _db.execute(
      'DELETE FROM logs WHERE created_at < @before',
      substitutionValues: {'before': before.toIso8601String()},
    );
  }
}
