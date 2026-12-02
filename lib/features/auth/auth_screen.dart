import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/gamepad_loader.dart';
import '../../core/glass.dart';
import '../../data/auth_repository.dart';
import '../dashboard/dashboard_screen.dart';

class AuthScreen extends StatefulWidget {const AuthScreen({super.key});@override State<AuthScreen> createState()=>_AuthScreenState();}
class _AuthScreenState extends State<AuthScreen>{final u=TextEditingController(),p=TextEditingController(),n=TextEditingController(),c=TextEditingController();String? error;AuthResult? pending;bool busy=false;
Future<void> login() async {setState(()=>busy=true);try{final result=await AuthRepository().login(u.text,p.text);if(result==null){setState(()=>error='بيانات الدخول غير صحيحة أو الحساب مقفل مؤقتًا');return;}
 if(result.mustChange){pending=result;setState(()=>error=null);return;}if(mounted)Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>DashboardScreen(userId:result.id,role:result.role)));}
catch(e){setState(()=>error='تعذر تسجيل الدخول');}finally{if(mounted)setState(()=>busy=false);}}
Future<void> change() async {if(n.text!=c.text){setState(()=>error='كلمتا المرور غير متطابقتين');return;}if(n.text.length<10){setState(()=>error='الحد الأدنى 10 أحرف');return;}
 await AuthRepository().changePassword(pending!.id,n.text);if(mounted)Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>DashboardScreen(userId:pending!.id,role:pending!.role)));}
@override Widget build(BuildContext context)=>Scaffold(body:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:450),child:GlassCard(padding:const EdgeInsets.all(40),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 const Center(child:NeonGamepadIcon(size:64)),const SizedBox(height:12),Text(pending==null?'تسجيل دخول الموظف':'تغيير كلمة المرور لأول دخول',textAlign:TextAlign.center,style:const TextStyle(fontSize:30,fontWeight:FontWeight.bold)),const SizedBox(height:22),
 if(pending==null)...[TextField(controller:u,decoration:const InputDecoration(labelText:'اسم المستخدم')),const SizedBox(height:16),TextField(controller:p,obscureText:true,decoration:const InputDecoration(labelText:'كلمة المرور')),]
 else...[TextField(controller:n,obscureText:true,decoration:const InputDecoration(labelText:'كلمة المرور الجديدة')),const SizedBox(height:16),TextField(controller:c,obscureText:true,decoration:const InputDecoration(labelText:'تأكيد كلمة المرور'))],
 if(error!=null)Padding(padding:const EdgeInsets.only(top:10),child:Text(error!,style:const TextStyle(color:AppTheme.danger,fontSize:16))),const SizedBox(height:18),
 FilledButton(onPressed:busy?null:pending==null?login:change,child:Text(busy?'...':pending==null?'دخول':'حفظ كلمة المرور')),
 ])))));
}
