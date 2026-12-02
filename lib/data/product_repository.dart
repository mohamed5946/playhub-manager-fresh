import 'package:uuid/uuid.dart';
import 'database.dart';
import 'audit_repository.dart';

class ProductRepository {
  static const categories={'hot':'مشروبات ساخنة','cold':'مشروبات ساقعة','food':'مأكولات','snacks':'سناكس'};
  Future<List<Map<String,Object?>>> all({bool activeOnly=false}) => AppDatabase.instance.db.query('products',where:activeOnly?'active=1':null,orderBy:'category,name');
  Future<void> save({String? id,required String name,required String category,required double price,
    required bool active,required String actor}) async {
    if(!categories.containsKey(category)) throw ArgumentError('تصنيف غير معتمد');
    if(price<0) throw ArgumentError('السعر لا يمكن أن يكون سالبًا');
    final db=AppDatabase.instance.db; final values={'name':name,'category':category,'sale_price':price,'active':active?1:0};
    if(id==null){final key=const Uuid().v4();await db.insert('products',{'id':key,...values,'created_at':DateTime.now().toIso8601String()});
      await AuditRepository().record('product_created','product',entityId:key,actorId:actor,after:values);}
    else {final old=(await db.query('products',where:'id=?',whereArgs:[id])).first;await db.update('products',values,where:'id=?',whereArgs:[id]);
      await AuditRepository().record('product_updated','product',entityId:id,actorId:actor,before:old,after:values);}
  }
}
