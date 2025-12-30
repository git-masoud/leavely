import 'package:vacationy/models/models.dart';

class OrganizationModel {
  final String id;
  final String name;
  final String adminId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int defaultVacationDays;

  OrganizationModel({
    required this.id,
    required this.name,
    required this.adminId,
    required this.createdAt,
    required this.updatedAt,
    this.defaultVacationDays = 24,
  });

  factory OrganizationModel.fromSupabase(Map<String, dynamic> data) {
    return OrganizationModel(
      id: data['id']?.toString() ?? '',
      name: data['name']?.toString() ?? '',
      adminId: data['admin_id']?.toString() ?? data['adminId']?.toString() ?? '',
      createdAt: ModelUtils.parseDateTime(data['created_at'] ?? data['createdAt']),
      updatedAt: ModelUtils.parseDateTime(data['updated_at'] ?? data['updatedAt']),
      defaultVacationDays: ModelUtils.parseInt(data['default_vacation_days'] ?? data['defaultVacationDays'] ?? 24),
    );
  }

  Map<String, dynamic> toSupabase() {
    return {
      'name': name,
      'admin_id': adminId,
      'default_vacation_days': defaultVacationDays,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  OrganizationModel copyWith({
    String? id,
    String? name,
    String? adminId,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? defaultVacationDays,
  }) {
    return OrganizationModel(
      id: id ?? this.id,
      name: name ?? this.name,
      adminId: adminId ?? this.adminId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      defaultVacationDays: defaultVacationDays ?? this.defaultVacationDays,
    );
  }
}
