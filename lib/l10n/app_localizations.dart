import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fa')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Leavly'**
  String get appTitle;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @requests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get requests;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @users.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get users;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @teamCalendar.
  ///
  /// In en, this message translates to:
  /// **'Team Calendar'**
  String get teamCalendar;

  /// No description provided for @remainingDays.
  ///
  /// In en, this message translates to:
  /// **'Remaining Days'**
  String get remainingDays;

  /// No description provided for @vacationDays.
  ///
  /// In en, this message translates to:
  /// **'Vacation Days'**
  String get vacationDays;

  /// No description provided for @vacationDaysPerYear.
  ///
  /// In en, this message translates to:
  /// **'Vacation Days Per Year'**
  String get vacationDaysPerYear;

  /// No description provided for @newRequest.
  ///
  /// In en, this message translates to:
  /// **'New Request'**
  String get newRequest;

  /// No description provided for @myRequests.
  ///
  /// In en, this message translates to:
  /// **'My Requests'**
  String get myRequests;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get endDate;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @reason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reason;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @deny.
  ///
  /// In en, this message translates to:
  /// **'Deny'**
  String get deny;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @annual.
  ///
  /// In en, this message translates to:
  /// **'Annual Leave'**
  String get annual;

  /// No description provided for @sick.
  ///
  /// In en, this message translates to:
  /// **'Sick Leave'**
  String get sick;

  /// No description provided for @personal.
  ///
  /// In en, this message translates to:
  /// **'Personal Leave'**
  String get personal;

  /// No description provided for @unpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid Leave'**
  String get unpaid;

  /// No description provided for @draft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get draft;

  /// No description provided for @pendingApproval.
  ///
  /// In en, this message translates to:
  /// **'Pending Approval'**
  String get pendingApproval;

  /// No description provided for @approved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get approved;

  /// No description provided for @rejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejected;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @farsi.
  ///
  /// In en, this message translates to:
  /// **'فارسی'**
  String get farsi;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @addUser.
  ///
  /// In en, this message translates to:
  /// **'Add User'**
  String get addUser;

  /// No description provided for @editUser.
  ///
  /// In en, this message translates to:
  /// **'Edit User'**
  String get editUser;

  /// No description provided for @removeUser.
  ///
  /// In en, this message translates to:
  /// **'Remove User'**
  String get removeUser;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user;

  /// No description provided for @manager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get manager;

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete?'**
  String get confirmDelete;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @reviewNotes.
  ///
  /// In en, this message translates to:
  /// **'Review Notes'**
  String get reviewNotes;

  /// No description provided for @totalDays.
  ///
  /// In en, this message translates to:
  /// **'Total Days'**
  String get totalDays;

  /// No description provided for @createdAt.
  ///
  /// In en, this message translates to:
  /// **'Created At'**
  String get createdAt;

  /// No description provided for @updatedAt.
  ///
  /// In en, this message translates to:
  /// **'Updated At'**
  String get updatedAt;

  /// No description provided for @conflictWarning.
  ///
  /// In en, this message translates to:
  /// **'This request conflicts with existing vacation'**
  String get conflictWarning;

  /// No description provided for @insufficientDays.
  ///
  /// In en, this message translates to:
  /// **'Insufficient vacation days'**
  String get insufficientDays;

  /// No description provided for @invalidDateRange.
  ///
  /// In en, this message translates to:
  /// **'Invalid date range'**
  String get invalidDateRange;

  /// No description provided for @requestSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Request submitted successfully'**
  String get requestSubmitted;

  /// No description provided for @requestApproved.
  ///
  /// In en, this message translates to:
  /// **'Request approved'**
  String get requestApproved;

  /// No description provided for @requestRejected.
  ///
  /// In en, this message translates to:
  /// **'Request rejected'**
  String get requestRejected;

  /// No description provided for @requestCancelled.
  ///
  /// In en, this message translates to:
  /// **'Request cancelled'**
  String get requestCancelled;

  /// No description provided for @upcomingVacations.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Vacations'**
  String get upcomingVacations;

  /// No description provided for @recentRequests.
  ///
  /// In en, this message translates to:
  /// **'Recent Requests'**
  String get recentRequests;

  /// No description provided for @teamOverview.
  ///
  /// In en, this message translates to:
  /// **'Team Overview'**
  String get teamOverview;

  /// No description provided for @pendingRequests.
  ///
  /// In en, this message translates to:
  /// **'Pending Requests'**
  String get pendingRequests;

  /// No description provided for @noRequests.
  ///
  /// In en, this message translates to:
  /// **'No requests yet'**
  String get noRequests;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get noNotifications;

  /// No description provided for @markAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as Read'**
  String get markAsRead;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get viewDetails;

  /// No description provided for @filterByStatus.
  ///
  /// In en, this message translates to:
  /// **'Filter by Status'**
  String get filterByStatus;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @searchUsers.
  ///
  /// In en, this message translates to:
  /// **'Search users'**
  String get searchUsers;

  /// No description provided for @noUsers.
  ///
  /// In en, this message translates to:
  /// **'No users found'**
  String get noUsers;

  /// No description provided for @editRequest.
  ///
  /// In en, this message translates to:
  /// **'Edit Request'**
  String get editRequest;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @requestUpdated.
  ///
  /// In en, this message translates to:
  /// **'Request updated successfully'**
  String get requestUpdated;

  /// No description provided for @cancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel Request'**
  String get cancelRequest;

  /// No description provided for @confirmCancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel this request?'**
  String get confirmCancelRequest;

  /// No description provided for @markAllAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllAsRead;

  /// No description provided for @noVacationsOnDay.
  ///
  /// In en, this message translates to:
  /// **'No vacations on this day'**
  String get noVacationsOnDay;

  /// No description provided for @enterReason.
  ///
  /// In en, this message translates to:
  /// **'Enter reason for vacation'**
  String get enterReason;

  /// No description provided for @selectStartDateFirst.
  ///
  /// In en, this message translates to:
  /// **'Please select start date first'**
  String get selectStartDateFirst;

  /// No description provided for @selectDates.
  ///
  /// In en, this message translates to:
  /// **'Please select dates'**
  String get selectDates;

  /// No description provided for @conflictDetected.
  ///
  /// In en, this message translates to:
  /// **'Conflict Detected'**
  String get conflictDetected;

  /// No description provided for @managerDashboard.
  ///
  /// In en, this message translates to:
  /// **'Manager Dashboard'**
  String get managerDashboard;

  /// No description provided for @welcomeUser.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}!'**
  String welcomeUser(String name);

  /// No description provided for @employees.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get employees;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @noPendingRequests.
  ///
  /// In en, this message translates to:
  /// **'No pending requests'**
  String get noPendingRequests;

  /// No description provided for @noEmployeesFound.
  ///
  /// In en, this message translates to:
  /// **'No employees found'**
  String get noEmployeesFound;

  /// No description provided for @daysRemaining.
  ///
  /// In en, this message translates to:
  /// **'{days} days remaining'**
  String daysRemaining(String days);

  /// No description provided for @allRequestsReviewed.
  ///
  /// In en, this message translates to:
  /// **'All requests have been reviewed'**
  String get allRequestsReviewed;

  /// No description provided for @errorLoadingRequests.
  ///
  /// In en, this message translates to:
  /// **'Error loading requests'**
  String get errorLoadingRequests;

  /// No description provided for @checkConsole.
  ///
  /// In en, this message translates to:
  /// **'Check console for details'**
  String get checkConsole;

  /// No description provided for @vacationStatus_draft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get vacationStatus_draft;

  /// No description provided for @vacationStatus_pending.
  ///
  /// In en, this message translates to:
  /// **'Pending Approval'**
  String get vacationStatus_pending;

  /// No description provided for @vacationStatus_approved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get vacationStatus_approved;

  /// No description provided for @vacationStatus_rejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get vacationStatus_rejected;

  /// No description provided for @vacationStatus_cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get vacationStatus_cancelled;

  /// No description provided for @vacationType_annual.
  ///
  /// In en, this message translates to:
  /// **'Annual Leave'**
  String get vacationType_annual;

  /// No description provided for @vacationType_sick.
  ///
  /// In en, this message translates to:
  /// **'Sick Leave'**
  String get vacationType_sick;

  /// No description provided for @vacationType_personal.
  ///
  /// In en, this message translates to:
  /// **'Personal Leave'**
  String get vacationType_personal;

  /// No description provided for @vacationType_unpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid Leave'**
  String get vacationType_unpaid;

  /// No description provided for @userRole_user.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get userRole_user;

  /// No description provided for @userRole_manager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get userRole_manager;

  /// No description provided for @userRole_admin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get userRole_admin;

  /// No description provided for @userRole_superAdmin.
  ///
  /// In en, this message translates to:
  /// **'Super Admin'**
  String get userRole_superAdmin;

  /// No description provided for @notificationType_requestSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Request Submitted'**
  String get notificationType_requestSubmitted;

  /// No description provided for @notificationType_requestApproved.
  ///
  /// In en, this message translates to:
  /// **'Request Approved'**
  String get notificationType_requestApproved;

  /// No description provided for @notificationType_requestRejected.
  ///
  /// In en, this message translates to:
  /// **'Request Rejected'**
  String get notificationType_requestRejected;

  /// No description provided for @notificationType_general.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notificationType_general;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'remaining'**
  String get remaining;

  /// No description provided for @userDeleted.
  ///
  /// In en, this message translates to:
  /// **'User deleted successfully'**
  String get userDeleted;

  /// No description provided for @errorDeletingUser.
  ///
  /// In en, this message translates to:
  /// **'Error deleting user'**
  String get errorDeletingUser;

  /// No description provided for @userAdded.
  ///
  /// In en, this message translates to:
  /// **'User added successfully'**
  String get userAdded;

  /// No description provided for @userUpdated.
  ///
  /// In en, this message translates to:
  /// **'User updated successfully'**
  String get userUpdated;

  /// No description provided for @deleteUser.
  ///
  /// In en, this message translates to:
  /// **'Delete User'**
  String get deleteUser;

  /// No description provided for @failedToCreateUser.
  ///
  /// In en, this message translates to:
  /// **'Failed to create user'**
  String get failedToCreateUser;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @registerOrganization.
  ///
  /// In en, this message translates to:
  /// **'Register New Organization'**
  String get registerOrganization;

  /// No description provided for @vacationManagement.
  ///
  /// In en, this message translates to:
  /// **'Vacation Management'**
  String get vacationManagement;

  /// No description provided for @createNewOrganization.
  ///
  /// In en, this message translates to:
  /// **'Create New Organization'**
  String get createNewOrganization;

  /// No description provided for @organizationName.
  ///
  /// In en, this message translates to:
  /// **'Organization Name'**
  String get organizationName;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @registrationFailed.
  ///
  /// In en, this message translates to:
  /// **'Registration failed'**
  String get registrationFailed;

  /// No description provided for @organizationSettings.
  ///
  /// In en, this message translates to:
  /// **'Organization Settings'**
  String get organizationSettings;

  /// No description provided for @errorLoadingSettings.
  ///
  /// In en, this message translates to:
  /// **'Error loading settings'**
  String get errorLoadingSettings;

  /// No description provided for @settingsSavedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Settings saved successfully'**
  String get settingsSavedSuccessfully;

  /// No description provided for @organizationNotFound.
  ///
  /// In en, this message translates to:
  /// **'Organization not found'**
  String get organizationNotFound;

  /// No description provided for @defaultAnnualLeaveDays.
  ///
  /// In en, this message translates to:
  /// **'Default Annual Leave Days'**
  String get defaultAnnualLeaveDays;

  /// No description provided for @defaultVacationDaysHelper.
  ///
  /// In en, this message translates to:
  /// **'Default number of vacation days for new employees'**
  String get defaultVacationDaysHelper;

  /// No description provided for @pleaseEnterValue.
  ///
  /// In en, this message translates to:
  /// **'Please enter a value'**
  String get pleaseEnterValue;

  /// No description provided for @pleaseEnterValidNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid number'**
  String get pleaseEnterValidNumber;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @superAdminDashboard.
  ///
  /// In en, this message translates to:
  /// **'Super Admin Dashboard'**
  String get superAdminDashboard;

  /// No description provided for @noOrganizationsFound.
  ///
  /// In en, this message translates to:
  /// **'No organizations found'**
  String get noOrganizationsFound;

  /// No description provided for @adminIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Admin ID: {id}'**
  String adminIdLabel(String id);

  /// No description provided for @resetAdminPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Admin Password'**
  String get resetAdminPassword;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @confirmResetAdminPassword.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to reset the password for the admin of {name}?'**
  String confirmResetAdminPassword(String name);

  /// No description provided for @passwordResetSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset email sent to {email}'**
  String passwordResetSent(String email);

  /// No description provided for @adminUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'Admin user not found'**
  String get adminUserNotFound;

  /// No description provided for @deleteOrganization.
  ///
  /// In en, this message translates to:
  /// **'Delete Organization'**
  String get deleteOrganization;

  /// No description provided for @confirmDeleteOrganization.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {name}? This action cannot be undone and will delete all users and data associated with this organization.'**
  String confirmDeleteOrganization(String name);

  /// No description provided for @organizationDeleted.
  ///
  /// In en, this message translates to:
  /// **'Organization deleted successfully'**
  String get organizationDeleted;

  /// No description provided for @sendPasswordReset.
  ///
  /// In en, this message translates to:
  /// **'Send password reset email to {email}?'**
  String sendPasswordReset(String email);

  /// No description provided for @passwordResetSentSimple.
  ///
  /// In en, this message translates to:
  /// **'Password reset email sent'**
  String get passwordResetSentSimple;

  /// No description provided for @failedToSendEmail.
  ///
  /// In en, this message translates to:
  /// **'Failed to send email'**
  String get failedToSendEmail;

  /// No description provided for @sendEmail.
  ///
  /// In en, this message translates to:
  /// **'Send Email'**
  String get sendEmail;

  /// No description provided for @notification_newRequest_title.
  ///
  /// In en, this message translates to:
  /// **'New Vacation Request'**
  String get notification_newRequest_title;

  /// No description provided for @notification_newRequest_message.
  ///
  /// In en, this message translates to:
  /// **'{name} submitted a vacation request'**
  String notification_newRequest_message(String name);

  /// No description provided for @notification_requestApproved_title.
  ///
  /// In en, this message translates to:
  /// **'Request Approved'**
  String get notification_requestApproved_title;

  /// No description provided for @notification_requestApproved_message.
  ///
  /// In en, this message translates to:
  /// **'Your vacation request has been approved'**
  String get notification_requestApproved_message;

  /// No description provided for @notification_requestRejected_title.
  ///
  /// In en, this message translates to:
  /// **'Request Rejected'**
  String get notification_requestRejected_title;

  /// No description provided for @notification_requestRejected_message.
  ///
  /// In en, this message translates to:
  /// **'Your vacation request for {startDate} - {endDate} has been rejected.'**
  String notification_requestRejected_message(Object endDate, Object startDate);

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fa'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fa':
      return AppLocalizationsFa();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
