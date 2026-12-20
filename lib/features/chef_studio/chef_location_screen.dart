import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class ChefLocationScreen extends StatefulWidget {
  const ChefLocationScreen({super.key});
  @override State<ChefLocationScreen> createState()=>_ChefLocationScreenState();
}
class _ChefLocationScreenState extends State<ChefLocationScreen>{
  final _city=TextEditingController(),_address=TextEditingController();
  bool _loading=true,_busy=false;
  double? _lat,_lng;
  String? _error;
  DocumentReference<Map<String,dynamic>>? get _ref {
    final uid=FirebaseAuth.instance.currentUser?.uid;
    return uid==null?null:FirebaseFirestore.instance.collection('cookApplications').doc(uid);
  }
  @override void initState(){super.initState();_load();}
  @override void dispose(){_city.dispose();_address.dispose();super.dispose();}
  Future<void> _load() async {
    try{
      final snap=await _ref?.get();final d=snap?.data()??{};
      _city.text=d['neighborhood'] as String? ?? '';
      _address.text=d['exactAddress'] as String? ?? '';
      _lat=(d['latitude'] as num?)?.toDouble();_lng=(d['longitude'] as num?)?.toDouble();
    }catch(e){_error=e.toString();}
    if(mounted)setState(()=>_loading=false);
  }
  Future<void> _position() async {
    setState(()=>_busy=true);
    try{
      if(!await Geolocator.isLocationServiceEnabled())throw StateError('Enable location services.');
      var permission=await Geolocator.checkPermission();
      if(permission==LocationPermission.denied)permission=await Geolocator.requestPermission();
      if(permission==LocationPermission.denied||permission==LocationPermission.deniedForever)throw StateError('Location permission was not granted.');
      final p=await Geolocator.getCurrentPosition(locationSettings:const LocationSettings(accuracy:LocationAccuracy.best));
      Placemark? m;
      try { final marks=await placemarkFromCoordinates(p.latitude,p.longitude); if(marks.isNotEmpty)m=marks.first; } catch (_) {}
      final cityParts=[m?.locality,m?.subAdministrativeArea,m?.administrativeArea].whereType<String>().where((s)=>s.trim().isNotEmpty).toList();
      final city=cityParts.isEmpty?null:cityParts.first;
      final address=[m?.street,m?.subLocality,m?.locality].whereType<String>().where((s)=>s.trim().isNotEmpty).toSet().join(', ');
      setState(() {
        _lat=p.latitude;
        _lng=p.longitude;
        if(city!=null)_city.text=city;
        if(address.isNotEmpty)_address.text=address;
      });
    }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}
    finally{if(mounted)setState(()=>_busy=false);}
  }
  Future<void> _save() async {
    if(_city.text.trim().isEmpty||_address.text.trim().isEmpty||_lat==null||_lng==null)return;
    setState(()=>_busy=true);
    try{
      final now=FieldValue.serverTimestamp();
      await _ref!.update({'neighborhood':_city.text.trim(),'exactAddress':_address.text.trim(),'latitude':_lat,'longitude':_lng,'updatedAt':now});
      final uid=FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance.collection('cooks').doc(uid).update({
        'neighborhood':{'en':_city.text.trim(),'fr':_city.text.trim(),'ar':_city.text.trim()},
        'latitude':_lat,'longitude':_lng,'updatedAt':now,
      });
      if(mounted){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Kitchen location updated.')));Navigator.pop(context);}
    }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}
    finally{if(mounted)setState(()=>_busy=false);}
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Kitchen location')),
    body:_loading?const Center(child:CircularProgressIndicator()):ListView(padding:const EdgeInsets.all(20),children:[
      const Text('Your kitchen address is private. You can update it whenever you move or change your cooking location.'),
      const SizedBox(height:18),
      FilledButton.tonalIcon(onPressed:_busy?null:_position,icon:const Icon(Icons.my_location),label:const Text('Position me / refresh GPS address')),
      if(_lat!=null&&_lng!=null)Padding(padding:const EdgeInsets.symmetric(vertical:10),child:Text('GPS: '+_lat!.toStringAsFixed(6)+', '+_lng!.toStringAsFixed(6))),
      TextField(controller:_city,decoration:const InputDecoration(labelText:'City')),
      const SizedBox(height:12),
      TextField(controller:_address,minLines:2,maxLines:3,decoration:const InputDecoration(labelText:'Exact kitchen address')),
      const SizedBox(height:20),
      FilledButton(onPressed:_busy?null:_save,child:_busy?const CircularProgressIndicator():const Text('Save location')),
      if(_error!=null)Text(_error!,style:TextStyle(color:Theme.of(context).colorScheme.error)),
    ]),
  );
}
