import 'package:uuid/uuid.dart';
import 'database.dart';

class DiagnosticsRepository {
  Future<void> write(String level, String message, [String? detail]) async {
    try {
      await AppDatabase.instance.db.insert('diagnostics_log', {
        'id': const Uuid().v4(), 'level': level, 'message': message,
        'detail': detail, 'created_at': DateTime.now().toIso8601String(),
      });
    } catch (_) { /* Diagnostics must never crash a business operation. */ }
  }
}
