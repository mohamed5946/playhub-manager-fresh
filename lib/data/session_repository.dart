import 'package:uuid/uuid.dart';
import '../domain/session_pricing.dart';
import 'database.dart';
import 'audit_repository.dart';

class SessionRepository {
  Future<void> start({required String partitionId,String? employeeId,required SessionType type,
    required double hourlyPrice}) async {
    if(hourlyPrice<=0) throw ArgumentError('حدد سعر الساعة من إعدادات الأدمن');
    await AppDatabase.instance.transaction((txn) async {
      final existing=await txn.query('sessions',where:'partition_id=? AND status IN (?,?)',whereArgs:[partitionId,'running','paused']);
      if(existing.isNotEmpty) throw StateError('الجهاز عليه جلسة بالفعل');
      await txn.insert('sessions',{'id':const Uuid().v4(),'partition_id':partitionId,'employee_id':employeeId,
        'session_type':type.name,'started_at':DateTime.now().toIso8601String(),'hourly_price_snapshot':hourlyPrice,
        'rounding_minutes':1,'status':'running','created_at':DateTime.now().toIso8601String()});
      await txn.update('partitions',{'status':'occupied'},where:'id=?',whereArgs:[partitionId]);
    });
    await AuditRepository().record('session_started','session',after:{'partition':partitionId,'type':type.name});
  }
  Future<void> pause(String id) async {
    final db=AppDatabase.instance.db;await db.update('sessions',{'status':'paused','paused_at':DateTime.now().toIso8601String()},where:'id=? AND status=?',whereArgs:[id,'running']);
  }
  Future<void> resume(String id) async {
    final db=AppDatabase.instance.db;final s=(await db.query('sessions',where:'id=?',whereArgs:[id])).first;
    final paused=DateTime.parse(s['paused_at'] as String);final delta=DateTime.now().difference(paused).inSeconds;
    await db.update('sessions',{'status':'running','paused_at':null,'accumulated_pause_seconds':(s['accumulated_pause_seconds'] as int)+delta},where:'id=?',whereArgs:[id]);
  }
  Future<Map<String,Object?>> finishAndInvoice({required String sessionId,required double discount,
    required double additions,required String paymentMethod,required double cash,required double electronic,
    String? employeeId}) async {
    return AppDatabase.instance.transaction((txn) async {
      final s=(await txn.query('sessions',where:'id=?',whereArgs:[sessionId])).first;
      if(s['status']=='completed') throw StateError('الجلسة تم تسويتها بالفعل');
      final start=DateTime.parse(s['started_at'] as String);final end=DateTime.now();
      final activePause=s['status']=='paused' && s['paused_at']!=null ? end.difference(DateTime.parse(s['paused_at'] as String)).inSeconds : 0;
      final elapsed=end.difference(start)-Duration(seconds:(s['accumulated_pause_seconds'] as int)+activePause);
      final policy=RoundingPolicy.values[(s['rounding_minutes'] as int)==5?1:(s['rounding_minutes'] as int)==15?2:0];
      final game=SessionPricing.gameAmount(elapsed:elapsed,hourlySnapshot:s['hourly_price_snapshot'] as double,policy:policy);
      final items=await txn.rawQuery('SELECT COALESCE(SUM(total),0) total FROM order_items WHERE session_id=?',[sessionId]);
      final productTotal=(items.first['total'] as num).toDouble();final subtotal=game+productTotal;
      final total=SessionPricing.invoiceTotal(game:game,products:productTotal,additions:additions,discount:discount);
      if(cash<0||electronic<0||discount<0||additions<0) throw ArgumentError('قيم الدفع والخصم والإضافات لا يمكن أن تكون سالبة');
      if(cash+electronic<total) throw StateError('المبلغ المدفوع أقل من إجمالي الفاتورة');
      if(paymentMethod=='cash' && electronic>0 || paymentMethod=='electronic' && cash>0 || paymentMethod=='mixed' && (cash<=0||electronic<=0)) throw StateError('راجع تقسيم طريقة الدفع');
      final id=const Uuid().v4();
      await txn.insert('invoices',{'id':id,'session_id':sessionId,'subtotal':subtotal,'discount':discount,'additions':additions,
        'total':total,'paid':cash+electronic,'change_due':(cash+electronic-total).clamp(0,double.infinity),
        'payment_method':paymentMethod,'cash_amount':cash,'electronic_amount':electronic,'employee_id':employeeId,'created_at':end.toIso8601String()});
      await txn.update('sessions',{'status':'completed','ended_at':end.toIso8601String(),'game_amount':game},where:'id=?',whereArgs:[sessionId]);
      await txn.update('partitions',{'status':'available'},where:'id=?',whereArgs:[s['partition_id']]);
      final shift=await txn.query('shifts',where:'employee_id=? AND closed_at IS NULL',whereArgs:[employeeId],limit:1);
      if(shift.isNotEmpty){await txn.insert('cash_movements',{'id':const Uuid().v4(),'shift_id':shift.first['id'],'kind':'invoice',
        'amount':cash,'note':'تحصيل فاتورة','invoice_id':id,'employee_id':employeeId,'created_at':end.toIso8601String()});}
      return {'invoice_id':id,'game':game,'products':productTotal,'total':total};
    });
  }
}
