import 'package:uuid/uuid.dart';
import 'database.dart';
import 'audit_repository.dart';

class PartitionRepository {
  Future<List<Map<String,Object?>>> active() => AppDatabase.instance.db.query('partitions',where:'archived=0',orderBy:'room_name');
  Future<void> save({String? id, required String name, required String deviceType, String? model,
    required String roomType, double? hourlyPrice, required String status, required String actor}) async {
    final db=AppDatabase.instance.db; final now=DateTime.now().toIso8601String();
    final data={'room_name':name,'device_type':deviceType,'model':model,'room_type':roomType,
      'hourly_price':hourlyPrice,'status':status};
    if(id==null){final newId=const Uuid().v4(); await db.insert('partitions',{'id':newId,...data,'created_at':now});
      await AuditRepository().record('partition_created','partition',entityId:newId,actorId:actor,after:data);}
    else {final before=(await db.query('partitions',where:'id=?',whereArgs:[id])).first;
      await db.update('partitions',data,where:'id=?',whereArgs:[id]);
      await AuditRepository().record('partition_updated','partition',entityId:id,actorId:actor,before:before,after:data);}
  }
  Future<void> setStatus(String id,String status,String actor) async {
    final db=AppDatabase.instance.db;
    if(status!='available') {
      final open=await db.query('sessions',where:'partition_id=? AND status IN (?,?)',whereArgs:[id,'running','paused']);
      if(open.isNotEmpty) throw StateError('لا يمكن تعطيل جهاز عليه جلسة نشطة');
    }
    await db.update('partitions',{'status':status},where:'id=?',whereArgs:[id]);
    await AuditRepository().record('partition_status_changed','partition',entityId:id,actorId:actor,after:{'status':status});
  }
}
