import 'package:vacationy/utils/constants.dart';

class ModelUtils {
  static DateTime parseDateTime(dynamic value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.parse(value);
    return DateTime.now();
  }

  static double parseDouble(dynamic value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static int parseInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}

// User Model
class UserModel {
  final String id;
  final String email;
  final String name;
  final UserRole role;
  final String orgId;
  final int vacationDaysPerYear;
  final double remainingDays;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    required this.orgId,
    required this.vacationDaysPerYear,
    required this.remainingDays,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromSupabase(Map<String, dynamic> data) {
    return UserModel(
      id: data['id']?.toString() ?? '',
      email: data['email']?.toString() ?? '',
      name: (data['full_name'] ?? data['name'] ?? '').toString(),
      role: UserRole.values.firstWhere(
        (e) => e.name == data['role']?.toString(),
        orElse: () => UserRole.user,
      ),
      orgId: data['org_id']?.toString() ?? data['orgId']?.toString() ?? '',
      vacationDaysPerYear: ModelUtils.parseInt(data['vacation_days_per_year'] ?? data['vacationDaysPerYear'] ?? 24),
      remainingDays: ModelUtils.parseDouble(data['remaining_days'] ?? data['remainingDays'] ?? 0),
      createdAt: ModelUtils.parseDateTime(data['created_at'] ?? data['createdAt']),
      updatedAt: ModelUtils.parseDateTime(data['updated_at'] ?? data['updatedAt']),
    );
  }

  Map<String, dynamic> toSupabase() {
    return {
      'email': email,
      'full_name': name,
      'role': role.name,
      'org_id': orgId,
      'vacation_days_per_year': vacationDaysPerYear,
      'remaining_days': remainingDays,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    UserRole? role,
    String? orgId,
    int? vacationDaysPerYear,
    double? remainingDays,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      orgId: orgId ?? this.orgId,
      vacationDaysPerYear: vacationDaysPerYear ?? this.vacationDaysPerYear,
      remainingDays: remainingDays ?? this.remainingDays,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

// Vacation Request Model
class VacationRequest {
  final String id;
  final String userId;
  final String orgId;
  final DateTime startDate;
  final DateTime endDate;
  final VacationType type;
  final String reason;
  final VacationStatus status;
  final int totalDays;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final String? reviewNotes;

  VacationRequest({
    required this.id,
    required this.userId,
    required this.orgId,
    required this.startDate,
    required this.endDate,
    required this.type,
    required this.reason,
    required this.status,
    required this.totalDays,
    required this.createdAt,
    required this.updatedAt,
    this.reviewedBy,
    this.reviewedAt,
    this.reviewNotes,
  });

  factory VacationRequest.fromSupabase(Map<String, dynamic> data) {
    return VacationRequest(
      id: data['id']?.toString() ?? '',
      userId: data['user_id']?.toString() ?? data['userId']?.toString() ?? '',
      orgId: data['org_id']?.toString() ?? data['orgId']?.toString() ?? '',
      startDate: ModelUtils.parseDateTime(data['start_date'] ?? data['startDate']),
      endDate: ModelUtils.parseDateTime(data['end_date'] ?? data['endDate']),
      type: VacationType.values.firstWhere(
        (e) => e.name == data['type']?.toString(),
        orElse: () => VacationType.annual,
      ),
      reason: data['reason']?.toString() ?? '',
      status: VacationStatus.values.firstWhere(
        (e) => e.name == data['status']?.toString(),
        orElse: () => VacationStatus.pending,
      ),
      totalDays: ModelUtils.parseInt(data['total_days'] ?? data['totalDays'] ?? 0),
      createdAt: ModelUtils.parseDateTime(data['created_at'] ?? data['createdAt']),
      updatedAt: ModelUtils.parseDateTime(data['updated_at'] ?? data['updatedAt']),
      reviewedBy: data['reviewed_by']?.toString() ?? data['reviewedBy']?.toString(),
      reviewedAt: (data['reviewed_at'] ?? data['reviewedAt']) != null
          ? ModelUtils.parseDateTime(data['reviewed_at'] ?? data['reviewedAt'])
          : null,
      reviewNotes: data['review_notes']?.toString() ?? data['reviewNotes']?.toString(),
    );
  }

  Map<String, dynamic> toSupabase() {
    return {
      'user_id': userId,
      'org_id': orgId,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'type': type.name,
      'reason': reason,
      'status': status.name,
      'total_days': totalDays,
      'updated_at': updatedAt.toIso8601String(),
      if (reviewedBy != null) 'reviewed_by': reviewedBy,
      if (reviewedAt != null) 'reviewed_at': reviewedAt!.toIso8601String(),
      if (reviewNotes != null) 'review_notes': reviewNotes,
    };
  }

  VacationRequest copyWith({
    String? id,
    String? userId,
    String? orgId,
    DateTime? startDate,
    DateTime? endDate,
    VacationType? type,
    String? reason,
    VacationStatus? status,
    int? totalDays,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? reviewedBy,
    DateTime? reviewedAt,
    String? reviewNotes,
  }) {
    return VacationRequest(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      orgId: orgId ?? this.orgId,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      type: type ?? this.type,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      totalDays: totalDays ?? this.totalDays,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      reviewNotes: reviewNotes ?? this.reviewNotes,
    );
  }

  bool get isPast => endDate.isBefore(DateTime.now());
  bool get isUpcoming => startDate.isAfter(DateTime.now());
  bool get isOngoing =>
      startDate.isBefore(DateTime.now()) && endDate.isAfter(DateTime.now());
}

// Notification Model
class NotificationModel {
  final String id;
  final String userId;
  final NotificationType type;
  final String title;
  final String message;
  final String requestId;
  final bool read;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.message,
    required this.requestId,
    required this.read,
    required this.createdAt,
  });

  factory NotificationModel.fromSupabase(Map<String, dynamic> data) {
    return NotificationModel(
      id: data['id']?.toString() ?? '',
      userId: data['user_id']?.toString() ?? data['userId']?.toString() ?? '',
      type: NotificationType.values.firstWhere(
        (e) => e.name == data['type']?.toString(),
        orElse: () => NotificationType.requestSubmitted,
      ),
      title: data['title']?.toString() ?? '',
      message: data['message']?.toString() ?? '',
      requestId: data['request_id']?.toString() ?? data['requestId']?.toString() ?? '',
      read: data['read'] == true,
      createdAt: ModelUtils.parseDateTime(data['created_at'] ?? data['createdAt']),
    );
  }

  Map<String, dynamic> toSupabase() {
    return {
      'user_id': userId,
      'type': type.name,
      'title': title,
      'message': message,
      'request_id': requestId,
      'read': read,
    };
  }

  NotificationModel copyWith({
    String? id,
    String? userId,
    NotificationType? type,
    String? title,
    String? message,
    String? requestId,
    bool? read,
    DateTime? createdAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      title: title ?? this.title,
      message: message ?? this.message,
      requestId: requestId ?? this.requestId,
      read: read ?? this.read,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

// Log Model
class LogModel {
  final String id;
  final String level; // error, info, warning
  final String message;
  final String? errorCode;
  final String? stackTrace;
  final String? userId;
  final String? orgId;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;

  LogModel({
    required this.id,
    required this.level,
    required this.message,
    this.errorCode,
    this.stackTrace,
    this.userId,
    this.orgId,
    required this.metadata,
    required this.createdAt,
  });

  factory LogModel.fromSupabase(Map<String, dynamic> data) {
    return LogModel(
      id: data['id']?.toString() ?? '',
      level: data['level']?.toString() ?? 'info',
      message: data['message']?.toString() ?? '',
      errorCode: data['error_code']?.toString() ?? data['errorCode']?.toString(),
      stackTrace: data['stack_trace']?.toString() ?? data['stackTrace']?.toString(),
      userId: data['user_id']?.toString() ?? data['userId']?.toString(),
      orgId: data['org_id']?.toString() ?? data['orgId']?.toString(),
      metadata: Map<String, dynamic>.from(data['metadata'] ?? {}),
      createdAt: ModelUtils.parseDateTime(data['created_at'] ?? data['createdAt']),
    );
  }

  Map<String, dynamic> toSupabase() {
    return {
      'level': level,
      'message': message,
      if (errorCode != null) 'error_code': errorCode,
      if (stackTrace != null) 'stack_trace': stackTrace,
      if (userId != null) 'user_id': userId,
      if (orgId != null) 'org_id': orgId,
      'metadata': metadata,
    };
  }
}
