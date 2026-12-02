import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'database.dart';

class AuditRepository {
  final _uuid = const Uuid();
  Future<void> record(String action, String entity, {String? entityId, String? actorId,
    Object? before, Object? after}) async {
    await AppDatabase.instance.db.insert('audit_log', {
      'id': _uuid.v4(), 'actor_id': actorId, 'action': action, 'entity': entity,
      'entity_id': entityId, 'before_json': before == null ? null : jsonEncode(before),
      'after_json': after == null ? null : jsonEncode(after), 'created_at': DateTime.now().toIso8601String(),
    });
  }
}
