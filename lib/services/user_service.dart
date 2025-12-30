import 'package:vacationy/models/models.dart';
import 'package:vacationy/utils/constants.dart';
import 'package:vacationy/services/database_service.dart';

class UserService {
  final DatabaseService _db = DatabaseService();

  UserService();

  // Get all users (for managers) - Polling Stream
  Stream<List<UserModel>> getAllUsers(String orgId) async* {
    while (true) {
      final results = await _db.query(
        'SELECT * FROM profiles WHERE org_id = @orgId AND role != @adminRole ORDER BY full_name',
        substitutionValues: {
          'orgId': orgId,
          'adminRole': UserRole.admin.name,
        },
      );
      yield results.map((map) => UserModel.fromSupabase(map)).toList();
      await Future.delayed(const Duration(seconds: 10));
    }
  }

  // Get user by ID
  Future<UserModel?> getUserById(String userId) async {
    final response = await _db.single(
      'SELECT * FROM profiles WHERE id = @id',
      substitutionValues: {'id': userId},
    );
    
    if (response != null) {
      return UserModel.fromSupabase(response);
    }
    return null;
  }

  // Update user
  Future<void> updateUser(UserModel user) async {
    await _db.execute(
      'UPDATE profiles SET full_name = @name, role = @role, vacation_days_per_year = @vacDays, remaining_days = @remDays, updated_at = @updatedAt '
      'WHERE id = @id',
      substitutionValues: {
        'id': user.id,
        'name': user.name,
        'role': user.role.name,
        'vacDays': user.vacationDaysPerYear,
        'remDays': user.remainingDays,
        'updatedAt': DateTime.now().toIso8601String(),
      },
    );
  }

  // Delete user
  Future<void> deleteUser(String userId) async {
    await _db.execute(
      'DELETE FROM profiles WHERE id = @id',
      substitutionValues: {'id': userId},
    );
  }

  // Reset user vacation days (yearly)
  Future<void> resetVacationDays(String userId) async {
    final user = await getUserById(userId);
    if (user != null) {
      await _db.execute(
        'UPDATE profiles SET remaining_days = @revDays, updated_at = @updatedAt WHERE id = @id',
        substitutionValues: {
          'id': userId,
          'revDays': user.vacationDaysPerYear.toDouble(),
          'updatedAt': DateTime.now().toIso8601String(),
        },
      );
    }
  }

  // Get users by role - Polling Stream
  Stream<List<UserModel>> getUsersByRole(UserRole role, String orgId) async* {
    while (true) {
      final results = await _db.query(
        'SELECT * FROM profiles WHERE org_id = @orgId AND role = @role ORDER BY full_name',
        substitutionValues: {
          'orgId': orgId,
          'role': role.name,
        },
      );
      yield results.map((map) => UserModel.fromSupabase(map)).toList();
      await Future.delayed(const Duration(seconds: 10));
    }
  }

  // Search users
  Future<List<UserModel>> searchUsers(String query, String orgId) async {
    final results = await _db.query(
      'SELECT * FROM profiles WHERE org_id = @orgId AND full_name ILIKE @query AND role != @adminRole ORDER BY full_name',
      substitutionValues: {
        'orgId': orgId,
        'query': '%$query%',
        'adminRole': UserRole.admin.name,
      },
    );

    return results.map((map) => UserModel.fromSupabase(map)).toList();
  }
}
