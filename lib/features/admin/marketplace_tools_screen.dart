import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Admin-only operational tools. Firestore rules remain the security boundary.
class MarketplaceToolsScreen extends StatefulWidget {
  const MarketplaceToolsScreen({super.key});
  @override
  State<MarketplaceToolsScreen> createState() => _MarketplaceToolsScreenState();
}
class _MarketplaceToolsScreenState extends State<MarketplaceToolsScreen> {
  final _commission = TextEditingController();
  final _promoCode = TextEditingController();
  final _promoPercent = TextEditingController();
  bool _loading = false;
  @override
  void dispose(){_commission.dispose();_promoCode.dispose();_promoPercent.dispose();super.dispose();}
  Future<void> _saveCommission() async {
    final value=double.tryParse(_commission.text.trim());
    if(value==null||value<0||value>30){_message('Enter a commission between 0 and 30%.');return;}
    setState(()=>_loading=true);
    try{await FirebaseFirestore.instance.collection('marketplace_config').doc('main').set({'commissionPercent':value,'updatedAt':FieldValue.serverTimestamp(),'updatedBy':FirebaseAuth.instance.currentUser?.uid},SetOptions(merge:true));_message('Commission settings saved.');}
    catch(e){_message('Could not save settings: $e');}finally{if(mounted)setState(()=>_loading=false);}
  }
  Future<void> _createPromotion() async {
    final code=_promoCode.text.trim().toUpperCase();final percent=double.tryParse(_promoPercent.text.trim());
    if(code.isEmpty||percent==null||percent<=0||percent>100){_message('Enter a promotion code and a discount from 1 to 100%.');return;}
    try{await FirebaseFirestore.instance.collection('promotions').doc(code).set({'code':code,'discountPercent':percent,'isActive':true,'createdAt':FieldValue.serverTimestamp(),'createdBy':FirebaseAuth.instance.currentUser?.uid});_promoCode.clear();_promoPercent.clear();_message('Promotion created.');}
    catch(e){_message('Could not create promotion: $e');}
  }
  void _message(String value){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(value)));}
  @override
  Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(18),children:[
    Text('Marketplace operations',style:Theme.of(context).textTheme.headlineSmall),const SizedBox(height:6),
    const Text('Commission, promotions, complaints, featured chefs and business reporting.'),
    const SizedBox(height:18),
    StreamBuilder<DocumentSnapshot<Map<String,dynamic>>>(stream:FirebaseFirestore.instance.collection('marketplace_config').doc('main').snapshots(),builder:(context,snapshot){
      final current=(snapshot.data?.data()?['commissionPercent'] as num?)?.toDouble()??0;
      if(_commission.text.isEmpty)_commission.text=current.toString();
      return Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('Platform commission',style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:8),
        Text('Current commission: ${current.toStringAsFixed(1)}%'),
        TextField(controller:_commission,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Commission percentage',suffixText:'%')),
        const SizedBox(height:10),FilledButton(onPressed:_loading?null:_saveCommission,child:Text(_loading?'Saving…':'Save commission')),
      ])));
    }),
    const SizedBox(height:12),
    Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text('Promotions and discounts',style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:8),
      TextField(controller:_promoCode,decoration:const InputDecoration(labelText:'Promotion code')),
      TextField(controller:_promoPercent,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Discount percentage',suffixText:'%')),
      const SizedBox(height:8),FilledButton.icon(onPressed:_createPromotion,icon:const Icon(Icons.add),label:const Text('Create promotion')),
      StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream:FirebaseFirestore.instance.collection('promotions').orderBy('createdAt',descending:true).limit(30).snapshots(),builder:(context,s){
        if(!s.hasData)return const LinearProgressIndicator();
        return Column(children:s.data!.docs.map((doc)=>SwitchListTile(title:Text((doc.data()['code']??'Promotion').toString()),subtitle:Text('${doc.data()['discountPercent']??0}% discount'),value:doc.data()['isActive']==true,onChanged:(v)=>doc.reference.update({'isActive':v,'updatedAt':FieldValue.serverTimestamp()}))).toList());
      }),
    ]))),
    const SizedBox(height:12),
    Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text('Customer complaints',style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:8),
      StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream:FirebaseFirestore.instance.collection('complaints').orderBy('createdAt',descending:true).limit(50).snapshots(),builder:(context,s){
        if(s.hasError)return Text('Complaint query: ${s.error}');
        if(!s.hasData)return const LinearProgressIndicator();
        if(s.data!.docs.isEmpty)return const Text('No complaints reported.');
        return Column(children:s.data!.docs.map((doc){final data=doc.data();return ListTile(title:Text((data['subject']??'Customer complaint').toString()),subtitle:Text('${data['description']??''}\nStatus: ${data['status']??'open'}'),isThreeLine:true,trailing:PopupMenuButton<String>(onSelected:(v)=>doc.reference.update({'status':v,'resolvedAt':v=='resolved'?FieldValue.serverTimestamp():null}),itemBuilder:(_)=>const [PopupMenuItem(value:'inReview',child:Text('In review')),PopupMenuItem(value:'resolved',child:Text('Resolved')),PopupMenuItem(value:'dismissed',child:Text('Dismiss'))]));}).toList());
      }),
    ]))),
    const SizedBox(height:12),
    Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text('Featured chefs',style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:8),
      StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream:FirebaseFirestore.instance.collection('cooks').where('isPublished',isEqualTo:true).limit(100).snapshots(),builder:(context,s){
        if(!s.hasData)return const LinearProgressIndicator();
        return Column(children:s.data!.docs.map((doc){final name=doc.data()['chefName']??doc.data()['name']??doc.id;return SwitchListTile(title:Text(name is Map?(name['en']??doc.id).toString():name.toString()),subtitle:Text(doc.id),value:doc.data()['isFeatured']==true,onChanged:(v)=>doc.reference.update({'isFeatured':v,'updatedAt':FieldValue.serverTimestamp()}));}).toList());
      }),
    ]))),
    const SizedBox(height:12),
    Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text('Marketplace reports',style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:8),
      StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream:FirebaseFirestore.instance.collection('orders').limit(500).snapshots(),builder:(context,s){
        if(!s.hasData)return const LinearProgressIndicator();
        final docs=s.data!.docs;final completed=docs.where((d)=>d.data()['status']=='completed').toList();
        final gross=completed.fold<int>(0,(sum,d){final data=d.data();final items=(data['items'] as List? ?? const []);final subtotal=items.fold<int>(0,(s,item){if(item is! Map)return s;return s+((item['price'] as num?)?.round()??0)*((item['qty'] as num?)?.round()??1);});return sum+subtotal+((data['deliveryFee'] as num?)?.round()??0)-((data['discountAmount'] as num?)?.round()??0);});
        final commission=completed.fold<int>(0,(sum,d)=>sum+((d.data()['commissionAmount'] as num?)?.round()??0));return Wrap(spacing:18,runSpacing:12,children:[_Metric(label:'Orders',value:docs.length.toString()),_Metric(label:'Completed',value:completed.length.toString()),_Metric(label:'Gross completed value',value:'$gross MAD'),_Metric(label:'Platform commission',value:'$commission MAD'),_Metric(label:'Chef net',value:'${gross-commission} MAD')]);
      }),
    ]))),
  ]);
}
class _Metric extends StatelessWidget{
  const _Metric({required this.label,required this.value});
  final String label,value;
  @override Widget build(BuildContext context)=>SizedBox(width:150,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(value,style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.bold)),Text(label,style:Theme.of(context).textTheme.bodySmall)]));
}
