import 'services/database_service.dart';

void main() async {
  final db = DatabaseService();
  print('Adding password_hash column to profiles table...');
  try {
    await db.execute('ALTER TABLE profiles ADD COLUMN IF NOT EXISTS password_hash TEXT');
    print('Done!');
  } catch (e) {
    print('Error: $e');
  }
}
