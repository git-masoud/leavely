import 'services/database_service.dart';

void main() async {
  final db = DatabaseService();
  try {
    await db.execute('CREATE EXTENSION IF NOT EXISTS "pgcrypto"');
    print('Extension setup complete!');
  } catch (e) {
    print('Error: $e');
  }
}
