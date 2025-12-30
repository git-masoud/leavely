import 'package:postgres/postgres.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Connection? _connection;

  Future<Connection> get connection async {
    if (_connection == null || _connection!.isOpen == false) {
      print('Connecting to PostgreSQL...');
      try {
        _connection = await Connection.open(
          Endpoint(
            host: dotenv.env['DB_HOST'] ?? '',
            port: int.tryParse(dotenv.env['DB_PORT'] ?? '27547') ?? 27547,
            database: dotenv.env['DB_NAME'] ?? '',
            username: dotenv.env['DB_USER'] ?? '',
            password: dotenv.env['DB_PASSWORD'] ?? '',
          ),
          settings: const ConnectionSettings(
            sslMode: SslMode.require,
          ),
        );
        print('Connected successfully!');
      } catch (e) {
        print('Connection failed: $e');
        rethrow;
      }
    }
    return _connection!;
  }

  Future<List<Map<String, dynamic>>> query(String sql, {Map<String, dynamic>? substitutionValues}) async {
    final conn = await connection;
    final result = await conn.execute(
      Sql.named(sql),
      parameters: substitutionValues,
    );
    
    return result.map((row) => row.toColumnMap()).toList();
  }

  Future<Map<String, dynamic>?> single(String sql, {Map<String, dynamic>? substitutionValues}) async {
    final results = await query(sql, substitutionValues: substitutionValues);
    if (results.isEmpty) return null;
    return results.first;
  }
  
  Future<void> execute(String sql, {Map<String, dynamic>? substitutionValues}) async {
    final conn = await connection;
    await conn.execute(
      Sql.named(sql),
      parameters: substitutionValues,
    );
  }
}
