import 'package:uuid/uuid.dart';
import '../core/password_hasher.dart';
import 'database.dart';
import 'audit_repository.dart';

class AuthResult { final String id, role; final bool mustChange; const AuthResult(this.id,this.role,this.mustChange); }
class AuthRepository {
  final _hasher=PasswordHasher();
  Future<void> createEmployee({required String username,required String temporaryPassword,required String role,required String actor}) async {
    final id=const Uuid().v4();final hash=await _hasher.hash(temporaryPassword);
    await AppDatabase.instance.db.insert('users',{'id':id,'username':username.trim(),'password_hash':hash,
      'role':role,'must_change':1,'created_at':DateTime.now().toIso8601String()});
    await AuditRepository().record('employee_created','user',entityId:id,actorId:actor,after:{'username':username,'role':role});
  }
  Future<AuthResult?> login(String username,String password) async {
    final db=AppDatabase.instance.db;
    final rows=await db.query('users',where:'username=? AND active=1',whereArgs:[username.trim()]);
    if(rows.isEmpty) return null;
    final user=rows.first;final id=user['id'] as String;
    final lock=user['locked_until'] as String?;
    if(lock!=null && DateTime.parse(lock).isAfter(DateTime.now())) return null;
    final ok=await _hasher.verify(password,user['password_hash'] as String);
    if(!ok){final count=(user['failed_attempts'] as int)+1;final until=count>=5?DateTime.now().add(const Duration(minutes:10)).toIso8601String():null;
      await db.update('users',{'failed_attempts':count,'locked_until':until},where:'id=?',whereArgs:[id]);
      await AuditRepository().record('login_failed','user',entityId:id);
      return null;}
    await db.update('users',{'failed_attempts':0,'locked_until':null},where:'id=?',whereArgs:[id]);
    return AuthResult(id,user['role'] as String,(user['must_change'] as int)==1);
  }
  Future<void> changePassword(String id,String password) async {
    final hash=await _hasher.hash(password);
    await AppDatabase.instance.db.update('users',{'password_hash':hash,'must_change':0},where:'id=?',whereArgs:[id]);
    await AuditRepository().record('password_changed','user',entityId:id);
  }
}
