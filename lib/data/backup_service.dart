import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:file_picker/file_picker.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'database.dart';
import 'diagnostics_repository.dart';

class BackupService {
  Future<String> createBackup() async {
    final db=AppDatabase.instance.db;final live=await AppDatabase.instance.filePath;
    final folder=path.dirname(live);final destination=path.join(folder,'PlayHub-backup-${DateTime.now().toIso8601String().replaceAll(':','-')}.sqlite');
    await db.execute("VACUUM INTO '${destination.replaceAll("'","''")}'");
    final check=await databaseFactoryFfi.openDatabase(destination,options:OpenDatabaseOptions(readOnly:true));
    try{final result=await check.rawQuery('PRAGMA integrity_check');if(result.first.values.first!='ok')throw StateError('Backup integrity check failed');}finally{await check.close();}
    await DiagnosticsRepository().write('info','backup_created',destination);return destination;
  }
  Future<bool> restoreBackup() async {
    final picked=await FilePicker.platform.pickFiles(type:FileType.custom,allowedExtensions:['sqlite','db'],withData:false);
    if(picked==null||picked.files.single.path==null)return false;
    final source=File(picked.files.single.path!);final check=await databaseFactoryFfi.openDatabase(source.path,options:OpenDatabaseOptions(readOnly:true));
    try{final result=await check.rawQuery('PRAGMA integrity_check');if(result.first.values.first!='ok')throw StateError('النسخة غير سليمة');}finally{await check.close();}
    final live=await AppDatabase.instance.filePath;await AppDatabase.instance.close();
    try{await source.copy(live);await AppDatabase.instance.open();await DiagnosticsRepository().write('warning','database_restored',source.path);return true;}
    catch(e){await AppDatabase.instance.open();await DiagnosticsRepository().write('error','restore_failed',e.toString());rethrow;}
  }
}
