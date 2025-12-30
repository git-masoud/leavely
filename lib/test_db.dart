import 'services/database_service.dart';

void main() async {
  final db = DatabaseService();
  try {
    final result = await db.query('SELECT tablename FROM pg_catalog.pg_tables WHERE schemaname NOT IN ('"'pg_catalog'"', '"'information_schema'"')');
    print('Tables: $result');
  } catch (e) {
    print('Error: $e');
  }
}
