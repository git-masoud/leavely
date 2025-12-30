import 'package:flutter/material.dart';
import 'package:vacationy/models/models.dart';
import 'package:vacationy/models/organization_model.dart';
import 'package:vacationy/utils/constants.dart';
import 'package:vacationy/utils/password_utils.dart';
import 'package:vacationy/services/database_service.dart';
import 'package:vacationy/services/notification_service.dart';
import 'package:vacationy/services/logging_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class AuthProvider with ChangeNotifier {
  final DatabaseService _db = DatabaseService();

  UserModel? _userModel;
  bool _isLoading = false;
  bool _isInitialLoading = true;
  String? _errorMessage;

  UserModel? get userModel => _userModel;
  bool get isLoading => _isLoading;
  bool get isInitialLoading => _isInitialLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _userModel != null;
  bool get isManager => _userModel?.role == UserRole.manager;
  bool get isAdmin => _userModel?.role == UserRole.admin;
  bool get isSuperAdmin => _userModel?.role == UserRole.superAdmin;

  // Compatibility getters
  get firebaseUser => _userModel != null ? this : null; // Simulated user object
  get currentUser => _userModel != null ? this : null; // Simulated user object
  String get id => _userModel?.id ?? '';
  String get uid => _userModel?.id ?? '';

  AuthProvider() {
    _tryAutoLogin();
  }

  Future<void> _tryAutoLogin() async {
    _isInitialLoading = true;
    notifyListeners();
    
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');
    if (userId != null) {
      await _loadUserData(userId);
      if (_userModel != null) {
        try {
          await NotificationService().initialize(userId);
        } catch (e) {
          debugPrint('Error initializing notifications: $e');
        }
      }
    }
    
    _isInitialLoading = false;
    notifyListeners();
  }

  Future<void> _loadUserData(String userId) async {
    try {
      final response = await _db.single(
        'SELECT * FROM profiles WHERE id = @id',
        substitutionValues: {'id': userId},
      );
      
      if (response != null) {
        _userModel = UserModel.fromSupabase(response);
      }
    } catch (e) {
      debugPrint('Error loading user data: $e');
    }
  }

  // Login with email and password
  Future<bool> login(String email, String password) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final response = await _db.single(
        'SELECT * FROM profiles WHERE email = @email',
        substitutionValues: {'email': email},
      );

      if (response == null) {
        throw Exception('User not found');
      }

      final hashedPassword = response['password_hash'];
      if (hashedPassword == null || !PasswordUtils.verifyPassword(password, hashedPassword)) {
        throw Exception('Invalid password');
      }

      _userModel = UserModel.fromSupabase(response);
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_id', _userModel!.id);

      await NotificationService().initialize(_userModel!.id);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      LoggingService().logError(
        'Login failed for user: $email',
        exception: e,
        metadata: {'email': email},
      );
      _isLoading = false;
      _errorMessage = 'Invalid email or password.';
      notifyListeners();
      return false;
    }
  }

  // Register new user (Manager only)
  Future<bool> register({
    required String email,
    required String password,
    required String name,
    required UserRole role,
    required String orgId,
    int vacationDaysPerYear = AppConstants.defaultVacationDaysPerYear,
  }) async {
    if (role == UserRole.superAdmin) {
      _errorMessage = 'Super Admin accounts can only be created manually.';
      notifyListeners();
      return false;
    }
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final uid = const Uuid().v4();
      final hashedPassword = PasswordUtils.hashPassword(password);
      final now = DateTime.now();

      await _db.execute(
        'INSERT INTO profiles (id, email, full_name, role, org_id, vacation_days_per_year, remaining_days, password_hash, created_at, updated_at) '
        'VALUES (@id, @email, @name, @role, @orgId, @vacDays, @remDays, @passwordHash, @createdAt, @updatedAt)',
        substitutionValues: {
          'id': uid,
          'email': email,
          'name': name,
          'role': role.name,
          'orgId': orgId,
          'vacDays': vacationDaysPerYear,
          'remDays': vacationDaysPerYear.toDouble(),
          'passwordHash': hashedPassword,
          'createdAt': now,
          'updatedAt': now,
        },
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Registration Error: $e');
      LoggingService().logError(
        'Registration failed for user: $email',
        exception: e,
        metadata: {'email': email, 'role': role.name, 'orgId': orgId},
      );
      _isLoading = false;
      _errorMessage = 'An error occurred during registration.';
      notifyListeners();
      return false;
    }
  }

  // Register new Organization and Admin
  Future<bool> registerOrganization({
    required String orgName,
    required String adminName,
    required String email,
    required String password,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final adminId = const Uuid().v4();
      final orgId = const Uuid().v4();
      final hashedPassword = PasswordUtils.hashPassword(password);
      final now = DateTime.now();

      // 1. Create Organization
      await _db.execute(
        'INSERT INTO organizations (id, name, admin_id, created_at, updated_at) '
        'VALUES (@id, @name, @adminId, @createdAt, @updatedAt)',
        substitutionValues: {
          'id': orgId,
          'name': orgName,
          'adminId': adminId,
          'createdAt': now,
          'updatedAt': now,
        },
      );

      // 2. Create Admin Profile
      await _db.execute(
        'INSERT INTO profiles (id, email, full_name, role, org_id, vacation_days_per_year, remaining_days, password_hash, created_at, updated_at) '
        'VALUES (@id, @email, @name, @role, @orgId, @vacDays, @remDays, @passwordHash, @createdAt, @updatedAt)',
        substitutionValues: {
          'id': adminId,
          'email': email,
          'name': adminName,
          'role': UserRole.admin.name,
          'orgId': orgId,
          'vacDays': 0,
          'remDays': 0.0,
          'passwordHash': hashedPassword,
          'createdAt': now,
          'updatedAt': now,
        },
      );

      _userModel = UserModel(
        id: adminId,
        email: email,
        name: adminName,
        role: UserRole.admin,
        orgId: orgId,
        vacationDaysPerYear: 0,
        remainingDays: 0,
        createdAt: now,
        updatedAt: now,
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_id', adminId);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Org Registration Error: $e');
      LoggingService().logError(
        'Org registration failed for user: $email',
        exception: e,
        metadata: {'email': email, 'orgName': orgName, 'adminName': adminName},
      );
      _isLoading = false;
      _errorMessage = 'An error occurred during organization registration.';
      notifyListeners();
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
    _userModel = null;
    notifyListeners();
  }

  // Reset password (Simulated for custom DB)
  Future<bool> resetPassword(String email) async {
    _errorMessage = 'Password reset must be handled by an administrator.';
    notifyListeners();
    return false;
  }

  // Update user data
  Future<void> updateUserData(UserModel updatedUser) async {
    try {
      await _db.execute(
        'UPDATE profiles SET full_name = @name, role = @role, vacation_days_per_year = @vacDays, remaining_days = @remDays, updated_at = @updatedAt '
        'WHERE id = @id',
        substitutionValues: {
          'id': updatedUser.id,
          'name': updatedUser.name,
          'role': updatedUser.role.name,
          'vacDays': updatedUser.vacationDaysPerYear,
          'remDays': updatedUser.remainingDays,
          'updatedAt': DateTime.now().toIso8601String(),
        },
      );
      
      if (_userModel?.id == updatedUser.id) {
        _userModel = updatedUser;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating user data: $e');
      rethrow;
    }
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
