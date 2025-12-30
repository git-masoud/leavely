import 'package:vacationy/models/organization_model.dart';
import 'package:vacationy/services/database_service.dart';
import 'package:uuid/uuid.dart';

class OrganizationService {
  final DatabaseService _db = DatabaseService();

  OrganizationService();

  // Create organization
  Future<String> createOrganization(String name, String adminId) async {
    final orgId = const Uuid().v4();
    final now = DateTime.now();

    await _db.execute(
      'INSERT INTO organizations (id, name, admin_id, created_at, updated_at) '
      'VALUES (@id, @name, @adminId, @createdAt, @updatedAt)',
      substitutionValues: {
        'id': orgId,
        'name': name,
        'adminId': adminId,
        'createdAt': now.toIso8601String(),
        'updatedAt': now.toIso8601String(),
      },
    );

    return orgId;
  }

  // Get organization by ID
  Future<OrganizationModel?> getOrganizationById(String orgId) async {
    final response = await _db.single(
      'SELECT * FROM organizations WHERE id = @id',
      substitutionValues: {'id': orgId},
    );
    
    if (response != null) {
      return OrganizationModel.fromSupabase(response);
    }
    return null;
  }

  // Alias for UI compatibility
  Future<OrganizationModel?> getOrganization(String orgId) => getOrganizationById(orgId);

  // Update organization
  Future<void> updateOrganization(OrganizationModel org) async {
    await _db.execute(
      'UPDATE organizations SET name = @name, updated_at = @updatedAt WHERE id = @id',
      substitutionValues: {
        'id': org.id,
        'name': org.name,
        'updatedAt': DateTime.now().toIso8601String(),
      },
    );
  }

  // Delete organization
  Future<void> deleteOrganization(String orgId) async {
    // Cascade delete handles profiles and vacation_requests
    await _db.execute(
      'DELETE FROM organizations WHERE id = @id',
      substitutionValues: {'id': orgId},
    );
  }

  // Get all organizations (for Super Admin) - Polling Stream
  Stream<List<OrganizationModel>> getAllOrganizations() async* {
    while (true) {
      final results = await _db.query(
        'SELECT * FROM organizations ORDER BY name ASC',
      );
      yield results.map((map) => OrganizationModel.fromSupabase(map)).toList();
      await Future.delayed(const Duration(seconds: 20));
    }
  }
}
