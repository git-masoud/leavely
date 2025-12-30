import 'package:flutter/material.dart';

// App Constants
class AppConstants {
  static const String appName = 'Leavly';
  static const int defaultVacationDaysPerYear = 24;
}

// Vacation Status Enum
enum VacationStatus {
  draft,
  pending,
  approved,
  rejected,
  cancelled;

  String get displayName {
    switch (this) {
      case VacationStatus.draft:
        return 'Draft';
      case VacationStatus.pending:
        return 'Pending Approval';
      case VacationStatus.approved:
        return 'Approved';
      case VacationStatus.rejected:
        return 'Rejected';
      case VacationStatus.cancelled:
        return 'Cancelled';
    }
  }

  Color get color {
    switch (this) {
      case VacationStatus.draft:
        return Colors.grey;
      case VacationStatus.pending:
        return Colors.orange;
      case VacationStatus.approved:
        return Colors.green;
      case VacationStatus.rejected:
        return Colors.red;
      case VacationStatus.cancelled:
        return Colors.blueGrey;
    }
  }
}

// Vacation Type Enum
enum VacationType {
  annual,
  sick,
  personal,
  unpaid;

  String get displayName {
    switch (this) {
      case VacationType.annual:
        return 'Annual Leave';
      case VacationType.sick:
        return 'Sick Leave';
      case VacationType.personal:
        return 'Personal Leave';
      case VacationType.unpaid:
        return 'Unpaid Leave';
    }
  }

  IconData get icon {
    switch (this) {
      case VacationType.annual:
        return Icons.event_available;
      case VacationType.sick:
        return Icons.local_hospital;
      case VacationType.personal:
        return Icons.person;
      case VacationType.unpaid:
        return Icons.money_off;
    }
  }
}

// User Role Enum
enum UserRole {
  user,
  manager,
  admin,
  superAdmin;

  String get displayName {
    switch (this) {
      case UserRole.user:
        return 'User';
      case UserRole.manager:
        return 'Manager';
      case UserRole.admin:
        return 'Admin';
      case UserRole.superAdmin:
        return 'Super Admin';
    }
  }
}

// Notification Type Enum
enum NotificationType {
  requestSubmitted,
  requestApproved,
  requestRejected,
  general;

  String get displayName {
    switch (this) {
      case NotificationType.requestSubmitted:
        return 'Request Submitted';
      case NotificationType.requestApproved:
        return 'Request Approved';
      case NotificationType.requestRejected:
        return 'Request Rejected';
      case NotificationType.general:
        return 'Notification';
    }
  }

  IconData get icon {
    switch (this) {
      case NotificationType.requestSubmitted:
        return Icons.send;
      case NotificationType.requestApproved:
        return Icons.check_circle;
      case NotificationType.requestRejected:
        return Icons.cancel;
      case NotificationType.general:
        return Icons.notifications;
    }
  }
}
