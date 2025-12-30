// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Leavly';

  @override
  String get login => 'Login';

  @override
  String get logout => 'Logout';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get name => 'Name';

  @override
  String get register => 'Register';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get requests => 'Requests';

  @override
  String get calendar => 'Calendar';

  @override
  String get profile => 'Profile';

  @override
  String get users => 'Users';

  @override
  String get pending => 'Pending';

  @override
  String get teamCalendar => 'Team Calendar';

  @override
  String get remainingDays => 'Remaining Days';

  @override
  String get vacationDays => 'Vacation Days';

  @override
  String get vacationDaysPerYear => 'Vacation Days Per Year';

  @override
  String get newRequest => 'New Request';

  @override
  String get myRequests => 'My Requests';

  @override
  String get startDate => 'Start Date';

  @override
  String get endDate => 'End Date';

  @override
  String get type => 'Type';

  @override
  String get reason => 'Reason';

  @override
  String get status => 'Status';

  @override
  String get submit => 'Submit';

  @override
  String get cancel => 'Cancel';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get approve => 'Approve';

  @override
  String get deny => 'Deny';

  @override
  String get save => 'Save';

  @override
  String get annual => 'Annual Leave';

  @override
  String get sick => 'Sick Leave';

  @override
  String get personal => 'Personal Leave';

  @override
  String get unpaid => 'Unpaid Leave';

  @override
  String get draft => 'Draft';

  @override
  String get pendingApproval => 'Pending Approval';

  @override
  String get approved => 'Approved';

  @override
  String get rejected => 'Rejected';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get notifications => 'Notifications';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get farsi => 'فارسی';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String get addUser => 'Add User';

  @override
  String get editUser => 'Edit User';

  @override
  String get removeUser => 'Remove User';

  @override
  String get role => 'Role';

  @override
  String get user => 'User';

  @override
  String get manager => 'Manager';

  @override
  String get confirmDelete => 'Are you sure you want to delete?';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get reviewNotes => 'Review Notes';

  @override
  String get totalDays => 'Total Days';

  @override
  String get createdAt => 'Created At';

  @override
  String get updatedAt => 'Updated At';

  @override
  String get conflictWarning => 'This request conflicts with existing vacation';

  @override
  String get insufficientDays => 'Insufficient vacation days';

  @override
  String get invalidDateRange => 'Invalid date range';

  @override
  String get requestSubmitted => 'Request submitted successfully';

  @override
  String get requestApproved => 'Request approved';

  @override
  String get requestRejected => 'Request rejected';

  @override
  String get requestCancelled => 'Request cancelled';

  @override
  String get upcomingVacations => 'Upcoming Vacations';

  @override
  String get recentRequests => 'Recent Requests';

  @override
  String get teamOverview => 'Team Overview';

  @override
  String get pendingRequests => 'Pending Requests';

  @override
  String get noRequests => 'No requests yet';

  @override
  String get noNotifications => 'No notifications';

  @override
  String get markAsRead => 'Mark as Read';

  @override
  String get viewDetails => 'View Details';

  @override
  String get filterByStatus => 'Filter by Status';

  @override
  String get all => 'All';

  @override
  String get searchUsers => 'Search users';

  @override
  String get noUsers => 'No users found';

  @override
  String get editRequest => 'Edit Request';

  @override
  String get update => 'Update';

  @override
  String get requestUpdated => 'Request updated successfully';

  @override
  String get cancelRequest => 'Cancel Request';

  @override
  String get confirmCancelRequest =>
      'Are you sure you want to cancel this request?';

  @override
  String get markAllAsRead => 'Mark all as read';

  @override
  String get noVacationsOnDay => 'No vacations on this day';

  @override
  String get enterReason => 'Enter reason for vacation';

  @override
  String get selectStartDateFirst => 'Please select start date first';

  @override
  String get selectDates => 'Please select dates';

  @override
  String get conflictDetected => 'Conflict Detected';

  @override
  String get managerDashboard => 'Manager Dashboard';

  @override
  String welcomeUser(String name) {
    return 'Welcome, $name!';
  }

  @override
  String get employees => 'Employees';

  @override
  String get viewAll => 'View All';

  @override
  String get noPendingRequests => 'No pending requests';

  @override
  String get noEmployeesFound => 'No employees found';

  @override
  String daysRemaining(String days) {
    return '$days days remaining';
  }

  @override
  String get allRequestsReviewed => 'All requests have been reviewed';

  @override
  String get errorLoadingRequests => 'Error loading requests';

  @override
  String get checkConsole => 'Check console for details';

  @override
  String get vacationStatus_draft => 'Draft';

  @override
  String get vacationStatus_pending => 'Pending Approval';

  @override
  String get vacationStatus_approved => 'Approved';

  @override
  String get vacationStatus_rejected => 'Rejected';

  @override
  String get vacationStatus_cancelled => 'Cancelled';

  @override
  String get vacationType_annual => 'Annual Leave';

  @override
  String get vacationType_sick => 'Sick Leave';

  @override
  String get vacationType_personal => 'Personal Leave';

  @override
  String get vacationType_unpaid => 'Unpaid Leave';

  @override
  String get userRole_user => 'User';

  @override
  String get userRole_manager => 'Manager';

  @override
  String get userRole_admin => 'Admin';

  @override
  String get userRole_superAdmin => 'Super Admin';

  @override
  String get notificationType_requestSubmitted => 'Request Submitted';

  @override
  String get notificationType_requestApproved => 'Request Approved';

  @override
  String get notificationType_requestRejected => 'Request Rejected';

  @override
  String get notificationType_general => 'Notification';

  @override
  String get you => 'You';

  @override
  String get remaining => 'remaining';

  @override
  String get userDeleted => 'User deleted successfully';

  @override
  String get errorDeletingUser => 'Error deleting user';

  @override
  String get userAdded => 'User added successfully';

  @override
  String get userUpdated => 'User updated successfully';

  @override
  String get deleteUser => 'Delete User';

  @override
  String get failedToCreateUser => 'Failed to create user';

  @override
  String get error => 'Error';

  @override
  String get registerOrganization => 'Register New Organization';

  @override
  String get vacationManagement => 'Vacation Management';

  @override
  String get createNewOrganization => 'Create New Organization';

  @override
  String get organizationName => 'Organization Name';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get registrationFailed => 'Registration failed';

  @override
  String get organizationSettings => 'Organization Settings';

  @override
  String get errorLoadingSettings => 'Error loading settings';

  @override
  String get settingsSavedSuccessfully => 'Settings saved successfully';

  @override
  String get organizationNotFound => 'Organization not found';

  @override
  String get defaultAnnualLeaveDays => 'Default Annual Leave Days';

  @override
  String get defaultVacationDaysHelper =>
      'Default number of vacation days for new employees';

  @override
  String get pleaseEnterValue => 'Please enter a value';

  @override
  String get pleaseEnterValidNumber => 'Please enter a valid number';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get superAdminDashboard => 'Super Admin Dashboard';

  @override
  String get noOrganizationsFound => 'No organizations found';

  @override
  String adminIdLabel(String id) {
    return 'Admin ID: $id';
  }

  @override
  String get resetAdminPassword => 'Reset Admin Password';

  @override
  String get resetPassword => 'Reset Password';

  @override
  String confirmResetAdminPassword(String name) {
    return 'Are you sure you want to reset the password for the admin of $name?';
  }

  @override
  String passwordResetSent(String email) {
    return 'Password reset email sent to $email';
  }

  @override
  String get adminUserNotFound => 'Admin user not found';

  @override
  String get deleteOrganization => 'Delete Organization';

  @override
  String confirmDeleteOrganization(String name) {
    return 'Are you sure you want to delete $name? This action cannot be undone and will delete all users and data associated with this organization.';
  }

  @override
  String get organizationDeleted => 'Organization deleted successfully';

  @override
  String sendPasswordReset(String email) {
    return 'Send password reset email to $email?';
  }

  @override
  String get passwordResetSentSimple => 'Password reset email sent';

  @override
  String get failedToSendEmail => 'Failed to send email';

  @override
  String get sendEmail => 'Send Email';

  @override
  String get notification_newRequest_title => 'New Vacation Request';

  @override
  String notification_newRequest_message(String name) {
    return '$name submitted a vacation request';
  }

  @override
  String get notification_requestApproved_title => 'Request Approved';

  @override
  String get notification_requestApproved_message =>
      'Your vacation request has been approved';

  @override
  String get notification_requestRejected_title => 'Request Rejected';

  @override
  String notification_requestRejected_message(
      Object endDate, Object startDate) {
    return 'Your vacation request for $startDate - $endDate has been rejected.';
  }

  @override
  String get retry => 'Retry';
}
