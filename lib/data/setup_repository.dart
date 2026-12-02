import 'package:uuid/uuid.dart';
import '../core/password_hasher.dart';
import 'database.dart';
import 'audit_repository.dart';

class SetupRepository {
  final _hasher = PasswordHasher();
  final _uuid = const Uuid();
  Future<bool> isConfigured() async => (await AppDatabase.instance.db.query('app_meta', where: 'key=?', whereArgs: ['admin_hash'])).isNotEmpty;

  Future<void> configure(String password, int initialPartitions, double baseHourlyPrice) async {
    if (initialPartitions < 1) throw ArgumentError('يجب إنشاء جهاز واحد على الأقل');
    final hash = await _hasher.hash(password);
    final adminId = _uuid.v4();
    final now = DateTime.now().toIso8601String();
    await AppDatabase.instance.transaction((txn) async {
      await txn.insert('app_meta', {'key':'admin_hash','value':hash});
      // Login checks the users table only, so the admin must exist there too.
      // Without this row the admin can never log in after a restart.
      await txn.insert('users', {'id': adminId, 'username': 'admin', 'password_hash': hash,
        'role': 'admin', 'must_change': 0, 'created_at': now});
      await txn.insert('settings', {'key':'base_hourly_price','value':baseHourlyPrice.toString()});
      for (var i=1; i<=initialPartitions; i++) {
        await txn.insert('partitions', {'id':_uuid.v4(),'room_name':'Partition $i','device_type':'PS4',
          'room_type':'normal','status':'available','created_at':DateTime.now().toIso8601String()});
      }
    });
    await AuditRepository().record('initial_setup','system',after:{'partitions':initialPartitions});
  }
  Future<bool> verifyAdmin(String password) async {
    final rows=await AppDatabase.instance.db.query('app_meta',where:'key=?',whereArgs:['admin_hash']);
    if(rows.isEmpty) return false;
    return _hasher.verify(password, rows.first['value'] as String);
  }
}
