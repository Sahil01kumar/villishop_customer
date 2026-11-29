import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
Future<void> main() async {
 WidgetsFlutterBinding.ensureInitialized();
 const url=String.fromEnvironment('SUPABASE_URL'), key=String.fromEnvironment('SUPABASE_ANON_KEY');
 if(url.isNotEmpty&&key.isNotEmpty) await Supabase.initialize(url:url,anonKey:key);
 runApp(const PartnerApp());
}
class PartnerApp extends StatelessWidget { const PartnerApp({super.key});
 @override Widget build(BuildContext c)=>MaterialApp(title:'VilliShop Partner',theme:ThemeData(colorSchemeSeed:const Color(0xff176b45),useMaterial3:true),home:Supabase.instance.isInitialized?const PartnerHome():const Scaffold(body:Center(child:Text('Set SUPABASE_URL and SUPABASE_ANON_KEY using --dart-define'))));}
class PartnerHome extends StatefulWidget {const PartnerHome({super.key}); @override State<PartnerHome> createState()=>_PartnerHomeState();}
class _PartnerHomeState extends State<PartnerHome>{
 final db=Supabase.instance.client; List<Map<String,dynamic>> shops=[],orders=[]; bool busy=true; String? error;
 @override void initState(){super.initState();load();}
 Future<void> load() async {try{final u=db.auth.currentUser;if(u==null)throw Exception('Sign in required');final m=await db.from('shop_members').select('shop_id,shops(*)').eq('user_id',u.id);shops=m.map((e)=>Map<String,dynamic>.from(e['shops'] as Map)).toList();if(shops.isNotEmpty){orders=await db.from('orders').select('*,order_items(*)').inFilter('shop_id',shops.map((s)=>s['id'].toString()).toList()).order('created_at',ascending:false).limit(50);}error=null;}catch(e){error=e.toString();}if(mounted)setState(()=>busy=false);}
 Future<void> advance(String id,String status) async {final r=await db.functions.invoke('transition-order',body:{'order_id':id,'status':status});if(r.status>=400)throw Exception(r.data);await load();}
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('VilliShop Partner'),actions:[IconButton(onPressed:load,icon:const Icon(Icons.refresh))]),body:busy?const Center(child:CircularProgressIndicator()):error!=null?Center(child:Text(error!)):RefreshIndicator(onRefresh:load,child:ListView(padding:const EdgeInsets.all(16),children:[Text('My Shops',style:Theme.of(c).textTheme.titleLarge),...shops.map((s)=>Card(child:ListTile(title:Text(s['name']??'Shop'),subtitle:Text('Status: ${s['status']}')))),const SizedBox(height:20),Text('Recent Orders',style:Theme.of(c).textTheme.titleLarge),if(orders.isEmpty)const Text('No orders yet'),...orders.map((o)=>Card(child:ListTile(title:Text(o['order_number']??o['id']),subtitle:Text('₹${o['total_amount']} · ${o['status']}'),trailing:o['status']=='placed'?FilledButton(onPressed:()=>advance(o['id'],'accepted'),child:const Text('Accept')):o['status']=='accepted'?FilledButton(onPressed:()=>advance(o['id'],'packed'),child:const Text('Packed')):o['status']=='packed'?FilledButton(onPressed:()=>advance(o['id'],'ready_for_pickup'),child:const Text('Ready')):null))])));}
}
