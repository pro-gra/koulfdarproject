import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/session.dart';
import '../../data/models/order.dart';
import '../../data/providers/orders_providers.dart';
import '../../data/providers/session_providers.dart';
import '../../data/providers/studio_providers.dart';
import '../home/home_screen.dart' show StudioOrdersPage, StudioDishesPage, EarningsPage, OrderTile, dishEditor, tr;

/// A chef-only workspace. Buyer marketplace pages are not mounted here.
class ChefStudioScreen extends ConsumerStatefulWidget {
  const ChefStudioScreen({super.key, this.initialTab = 0});
  final int initialTab;
  @override
  ConsumerState<ChefStudioScreen> createState() => _ChefStudioScreenState();
}
class _ChefStudioScreenState extends ConsumerState<ChefStudioScreen> {
  late int _tab;
  @override void initState(){super.initState();_tab=widget.initialTab.clamp(0,4).toInt();}
  @override
  Widget build(BuildContext context) {
    if(ref.watch(sessionProvider).role!=AppRole.cook){WidgetsBinding.instance.addPostFrameCallback((_) {if(mounted)context.go('/b/home');});}
    final labels = [tr(context,'Dashboard','Tableau de bord','لوحة التحكم'),tr(context,'Orders','Commandes','الطلبات'),tr(context,'Menu','Menu','القائمة'),tr(context,'Earnings','Revenus','المداخيل'),tr(context,'Kitchen','Cuisine','المطبخ')];
    final pages = <Widget>[const _ChefDashboard(),const StudioOrdersPage(),const StudioDishesPage(),const EarningsPage(),const _ChefSettings()];
    final icons = [Icons.dashboard,Icons.receipt_long,Icons.restaurant_menu,Icons.payments,Icons.storefront];
    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading:false,title:const Text('Koulfdar · Chef Studio',style:TextStyle(fontWeight:FontWeight.w900)),actions:[
        IconButton(tooltip:'Switch to buyer',icon:const Icon(Icons.swap_horiz),onPressed:() async { await ref.read(sessionProvider.notifier).switchRole(AppRole.buyer); if(mounted) context.go('/b/home'); }),
      ]),
      body:SafeArea(child:IndexedStack(index:_tab,children:pages)),
      bottomNavigationBar:NavigationBar(selectedIndex:_tab,onDestinationSelected:(v)=>setState(()=>_tab=v),destinations:[for(var i=0;i<labels.length;i++) NavigationDestination(icon:Icon(icons[i]),label:labels[i])]),
    );
  }
}
class _ChefDashboard extends ConsumerWidget {
  const _ChefDashboard();
  @override
  Widget build(BuildContext context,WidgetRef ref) {
    final orders=ref.watch(cookOrdersProvider);
    final dishes=ref.watch(studioDishesProvider);
    final paused=ref.watch(cookPausedProvider);
    final now=DateTime.now();
    final today=orders.where((o)=>o.requestedTime.year==now.year&&o.requestedTime.month==now.month&&o.requestedTime.day==now.day).toList();
    final waiting=orders.where((o)=>o.status==OrderStatus.requested).length;
    final active=orders.where((o)=>[OrderStatus.accepted,OrderStatus.preparing,OrderStatus.ready].contains(o.status)).length;
    final done=orders.where((o)=>o.status==OrderStatus.completed).toList();
    final sales=done.fold<int>(0,(s,o)=>s+o.chefNet);
    final available=dishes.where((d)=>d.isActive&&d.moderationStatus=='available').length;
    return ListView(padding:const EdgeInsets.all(18),children:[
      Text(tr(context,'Your kitchen at a glance','Votre cuisine en un coup d’œil','نظرة عامة على مطبخك'),style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.w900)),
      const SizedBox(height:6),
      Text(tr(context,'Today’s activity and what needs your attention.','Activité du jour et tâches à suivre.','نشاط اليوم وما يحتاج انتباهك.')),
      const SizedBox(height:16),
      Card(child:SwitchListTile(value:!paused,onChanged:(v) async {try{await ref.read(cookPausedProvider.notifier).set(!v);}catch(e){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}},title:Text(paused?tr(context,'Kitchen closed','Cuisine fermée','المطبخ مغلق'):tr(context,'Accepting orders','Commandes ouvertes','أستقبل الطلبات')),subtitle:Text(paused?tr(context,'Customers cannot order now.','Les clients ne peuvent pas commander.','الزبائن لا يمكنهم الطلب الآن.'):tr(context,'Your available dishes can be ordered.','Vos plats disponibles peuvent être commandés.','يمكن طلب أطباقك المتاحة.')))),
      const SizedBox(height:12),
      GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:2,mainAxisSpacing:10,crossAxisSpacing:10,childAspectRatio:1.45,children:[
        _Stat(label:tr(context,'Today’s orders','Commandes du jour','طلبات اليوم'),value:today.length.toString(),icon:Icons.today),
        _Stat(label:tr(context,'Waiting','En attente','قيد الانتظار'),value:waiting.toString(),icon:Icons.notifications_active),
        _Stat(label:tr(context,'Confirmed / active','Confirmées / actives','مؤكدة / نشطة'),value:active.toString(),icon:Icons.task_alt),
        _Stat(label:tr(context,'Completed','Terminées','مكتملة'),value:done.length.toString(),icon:Icons.done_all),
        _Stat(label:tr(context,'Menu items available','Plats disponibles','وجبات متوفرة'),value:available.toString(),icon:Icons.restaurant_menu),
        _Stat(label:tr(context,'Chef net after commission','Net après commission','الصافي بعد العمولة'),value:sales.toString()+' MAD',icon:Icons.payments),
      ]),
      const SizedBox(height:18),
      _DailyCapacityCard(orders:orders),
      const SizedBox(height:20),
      Text(tr(context,'Latest orders','Dernières commandes','أحدث الطلبات'),style:Theme.of(context).textTheme.titleLarge),
      const SizedBox(height:10),
      if(orders.isEmpty) const Padding(padding:EdgeInsets.all(24),child:Center(child:Text('New orders will appear here.')))
      else ...orders.take(5).map((o)=>Padding(padding:const EdgeInsets.only(bottom:10),child:OrderTile(order:o,cookMode:true))),
      const SizedBox(height:14),
      FilledButton.icon(onPressed:()=>dishEditor(context,ref),icon:const Icon(Icons.add),label:Text(tr(context,'Add a meal to your menu','Ajouter un plat au menu','أضف وجبة للقائمة'))),
    ]);
  }
}
class _Stat extends StatelessWidget {
  const _Stat({required this.label,required this.value,required this.icon});
  final String label,value; final IconData icon;
  @override Widget build(BuildContext context)=>Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.center,children:[Icon(icon,color:Theme.of(context).colorScheme.primary),const Spacer(),Text(value,style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.w900)),Text(label,maxLines:2,overflow:TextOverflow.ellipsis,style:Theme.of(context).textTheme.bodySmall)])));
}
class _ChefSettings extends ConsumerWidget {
  const _ChefSettings();
  @override Widget build(BuildContext context,WidgetRef ref)=>ListView(padding:const EdgeInsets.all(20),children:[
    const Icon(Icons.soup_kitchen,size:52),
    Text(tr(context,'Your kitchen workspace','Votre espace cuisine','مساحة مطبخك'),style:Theme.of(context).textTheme.headlineSmall),
    Text(tr(context,'Manage your menu, availability, incoming orders and sales from this dedicated chef space.','Gérez votre menu, vos disponibilités, commandes et ventes depuis cet espace dédié.','سير القائمة والتوفر والطلبات والمبيعات من فضاء الطباخ الخاص بك.')),
    const SizedBox(height:20),
    ListTile(leading:const Icon(Icons.storefront_outlined),title:Text(tr(context,'Kitchen profile','Profil de la cuisine','ملف المطبخ')),subtitle:Text(tr(context,'Name, chef details, story, cuisine and delivery settings','Nom, profil, présentation, cuisine et livraison','اسم المطبخ ومعلومات الطباخ والتوصيل')),trailing:const Icon(Icons.chevron_right),onTap:()=>context.push('/chef/profile')),
    ListTile(leading:const Icon(Icons.location_on_outlined),title:Text(tr(context,'Kitchen address','Adresse de la cuisine','عنوان المطبخ')),subtitle:Text(tr(context,'View or update your private GPS location and address','Modifier votre position GPS et votre adresse privée','تحديث الموقع والعنوان الخاص')),trailing:const Icon(Icons.chevron_right),onTap:()=>context.push('/chef/location')),
    const SizedBox(height:20),
    OutlinedButton.icon(onPressed:() async {await ref.read(sessionProvider.notifier).signOut();ref.invalidate(ordersProvider);if(context.mounted)context.go('/welcome');},icon:const Icon(Icons.logout),label:Text(tr(context,'Sign out','Déconnexion','تسجيل الخروج'))),
  ]);
}

class _DailyCapacityCard extends StatefulWidget {
  const _DailyCapacityCard({required this.orders});
  final List<Order> orders;
  @override State<_DailyCapacityCard> createState()=>_DailyCapacityCardState();
}
class _DailyCapacityCardState extends State<_DailyCapacityCard>{
  int _limit=20;bool _loading=true;
  @override void initState(){super.initState();_load();}
  Future<void> _load() async {try{final uid=FirebaseAuth.instance.currentUser?.uid;if(uid==null)return;final doc=await FirebaseFirestore.instance.collection('cooks').doc(uid).get();if(mounted)setState(()=>_limit=(doc.data()?['maxDailyOrders'] as num?)?.toInt()??20);}finally{if(mounted)setState(()=>_loading=false);}}
  Future<void> _edit() async {final c=TextEditingController(text:_limit.toString());final value=await showDialog<int>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Daily order capacity'),content:TextField(controller:c,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Maximum orders per day')),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,int.tryParse(c.text)),child:const Text('Save'))]));c.dispose();if(value==null||value<1||value>300)return;final uid=FirebaseAuth.instance.currentUser?.uid;if(uid==null)return;await FirebaseFirestore.instance.collection('cooks').doc(uid).update({'maxDailyOrders':value,'updatedAt':FieldValue.serverTimestamp()});if(mounted)setState(()=>_limit=value);}
  @override Widget build(BuildContext context){final now=DateTime.now();final today=widget.orders.where((o)=>o.requestedTime.year==now.year&&o.requestedTime.month==now.month&&o.requestedTime.day==now.day&&o.status!=OrderStatus.cancelledByBuyer&&o.status!=OrderStatus.cancelledByCook&&o.status!=OrderStatus.declined).length;return Card(child:ListTile(leading:const Icon(Icons.speed),title:const Text('Daily order capacity'),subtitle:Text('$today / $_limit orders today'),trailing:TextButton(onPressed:_loading?null:_edit,child:const Text('Set limit'))));}
}
