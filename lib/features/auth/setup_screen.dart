import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/gamepad_loader.dart';
import '../../core/glass.dart';
import '../../data/setup_repository.dart';
import '../dashboard/dashboard_screen.dart';

class SetupScreen extends StatefulWidget { const SetupScreen({super.key}); @override State<SetupScreen> createState()=>_SetupScreenState(); }
class _SetupScreenState extends State<SetupScreen> {
 final a=TextEditingController(),b=TextEditingController(),count=TextEditingController(text:'4'),price=TextEditingController();bool busy=false;String? error;
 @override void dispose(){a.dispose();b.dispose();count.dispose();price.dispose();super.dispose();}
 Future<void> save() async {if(a.text!=b.text){setState(()=>error='كلمتا المرور غير متطابقتين');return;}
  final n=int.tryParse(count.text);if(n==null||n<1){setState(()=>error='عدد الأجهزة غير صحيح');return;}
  final hourly=double.tryParse(price.text);if(hourly==null||hourly<=0){setState(()=>error='أدخل سعر الساعة الأساسي من إعدادات المحل');return;}
  setState(()=>busy=true);try{await SetupRepository().configure(a.text,n,hourly);if(mounted)Navigator.of(context).pushReplacement(MaterialPageRoute(builder:(_)=>const DashboardScreen(userId:'owner',role:'admin')));}
  catch(e){setState(()=>error=e.toString());}finally{if(mounted)setState(()=>busy=false);}}
 @override Widget build(BuildContext context)=>Scaffold(body:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:520),child:GlassCard(padding:const EdgeInsets.all(40),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
  const Center(child:NeonGamepadIcon(size:64)),const SizedBox(height:12),const Text('تهيئة PlayHub Manager',textAlign:TextAlign.center,style:TextStyle(fontSize:30,fontWeight:FontWeight.bold)),
  const Text('أنشئ كلمة مرور الأدمن. لن تكون هناك كلمة مرور مدمجة.',textAlign:TextAlign.center),const SizedBox(height:24),
  TextField(controller:a,obscureText:true,decoration:const InputDecoration(labelText:'كلمة مرور الأدمن (10 أحرف على الأقل)')),
  const SizedBox(height:16),TextField(controller:b,obscureText:true,decoration:const InputDecoration(labelText:'تأكيد كلمة المرور')),
  const SizedBox(height:16),TextField(controller:count,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'عدد أجهزة البداية',helperText:'افتراضيًا 4 Partition = 4 غرف وأجهزة')),
  const SizedBox(height:16),TextField(controller:price,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'سعر الساعة الأساسي (ج.م)')),
  if(error!=null)Padding(padding:const EdgeInsets.only(top:10),child:Text(error!,style:const TextStyle(color:AppTheme.danger,fontSize:16))),const SizedBox(height:18),
  FilledButton(onPressed:busy?null:save,child:Text(busy?'جارٍ الحفظ...':'إنشاء محلي وبدء التشغيل')),
 ])))));
}
