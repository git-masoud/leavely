import 'package:vacationy/l10n/app_localizations.dart';
import 'package:vacationy/utils/constants.dart';
import 'package:vacationy/models/models.dart';

class LocalizationUtils {
  static String getVacationStatusName(AppLocalizations l10n, VacationStatus status) {
    switch (status) {
      case VacationStatus.draft:
        return l10n.vacationStatus_draft;
      case VacationStatus.pending:
        return l10n.vacationStatus_pending;
      case VacationStatus.approved:
        return l10n.vacationStatus_approved;
      case VacationStatus.rejected:
        return l10n.vacationStatus_rejected;
      case VacationStatus.cancelled:
        return l10n.vacationStatus_cancelled;
    }
  }

  static String getVacationTypeName(AppLocalizations l10n, VacationType type) {
    switch (type) {
      case VacationType.annual:
        return l10n.vacationType_annual;
      case VacationType.sick:
        return l10n.vacationType_sick;
      case VacationType.personal:
        return l10n.vacationType_personal;
      case VacationType.unpaid:
        return l10n.vacationType_unpaid;
    }
  }

  static String getUserRoleName(AppLocalizations l10n, UserRole role) {
    switch (role) {
      case UserRole.user:
        return l10n.userRole_user;
      case UserRole.manager:
        return l10n.userRole_manager;
      case UserRole.admin:
        return l10n.userRole_admin;
      case UserRole.superAdmin:
        return l10n.userRole_superAdmin;
    }
  }

  static String getNotificationTypeName(AppLocalizations l10n, NotificationType type) {
    switch (type) {
      case NotificationType.requestSubmitted:
        return l10n.notificationType_requestSubmitted;
      case NotificationType.requestApproved:
        return l10n.notificationType_requestApproved;
      case NotificationType.requestRejected:
        return l10n.notificationType_requestRejected;
      case NotificationType.general:
        return l10n.notificationType_general;
    }
  }

  static String getNotificationTitle(AppLocalizations l10n, NotificationModel notification) {
    switch (notification.type) {
      case NotificationType.requestSubmitted:
        return l10n.notification_newRequest_title;
      case NotificationType.requestApproved:
        return l10n.notification_requestApproved_title;
      case NotificationType.requestRejected:
        return l10n.notification_requestRejected_title;
      case NotificationType.general:
        return notification.title;
    }
  }

  static String getNotificationMessage(AppLocalizations l10n, NotificationModel notification) {
    switch (notification.type) {
      case NotificationType.requestSubmitted:
        final parts = notification.message.split(' ');
        final name = parts.isNotEmpty ? parts[0] : 'User';
        return l10n.notification_newRequest_message(name);
      case NotificationType.requestApproved:
        return l10n.notification_requestApproved_message;
      case NotificationType.requestRejected:
        // We don't have easy access to dates here without parsing the message or adding fields.
        // For now, return the title or a generic message.
        return l10n.notification_requestRejected_title;
      case NotificationType.general:
        return notification.message;
    }
  }
}
