import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class LocalLoggerService {
  static final LocalLoggerService _instance = LocalLoggerService._internal();
  factory LocalLoggerService() => _instance;
  LocalLoggerService._internal();

  static const String _logKey = 'local_error_logs';
  static const int _maxLogs = 50;

  Future<void> addLog(String message) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final logs = prefs.getStringList(_logKey) ?? [];
      
      final timestamp = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
      final logEntry = '[$timestamp] $message';
      
      logs.insert(0, logEntry);
      
      // Keep only recent logs
      if (logs.length > _maxLogs) {
        logs.removeRange(_maxLogs, logs.length);
      }
      
      await prefs.setStringList(_logKey, logs);
    } catch (e) {
      // Silently fail to avoid loops
    }
  }

  Future<List<String>> getLogs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList(_logKey) ?? [];
    } catch (e) {
      return ['Error reading local logs: $e'];
    }
  }

  Future<void> clearLogs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_logKey);
    } catch (e) {
      // Silently fail
    }
  }
}
