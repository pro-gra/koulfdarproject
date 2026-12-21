import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../../data/providers/session_providers.dart';
import '../../data/models/session.dart';

String _tr(BuildContext c,String en,String fr,String ar){switch(Localizations.localeOf(c).languageCode){case 'fr':return fr;case 'ar':return ar;default:return en;}}

String _cuisineLabel(BuildContext c,String key){switch(key){case 'Moroccan traditional':return _tr(c,'Moroccan traditional','Cuisine marocaine traditionnelle','الطبخ المغربي التقليدي');case 'Tagines':return _tr(c,'Tagines','Tajines','الطواجن');case 'Couscous':return _tr(c,'Couscous','Couscous','الكسكس');case 'Breakfast & msemen':return _tr(c,'Breakfast & msemen','Petit-déjeuner et msemen','الفطور والمسمن');case 'Pastries & bakery':return _tr(c,'Pastries & bakery','Pâtisseries et boulangerie','المعجنات والمخبوزات');case 'Desserts':return _tr(c,'Desserts','Desserts','الحلويات');case 'Healthy meals':return _tr(c,'Healthy meals','Repas équilibrés','وجبات صحية');case 'Soups':return _tr(c,'Soups','Soupes','الشوربات');case 'Seafood':return _tr(c,'Seafood','Fruits de mer','المأكولات البحرية');case 'Grilled dishes':return _tr(c,'Grilled dishes','Grillades','المشويات');case 'Vegetarian':return _tr(c,'Vegetarian','Végétarien','أطباق نباتية');case 'Street food':return _tr(c,'Street food','Street food','أكلات الشارع');default:return key;}}

class CookApplicationScreen extends ConsumerStatefulWidget {
  const CookApplicationScreen({super.key});
  @override ConsumerState<CookApplicationScreen> createState()=>_CookApplicationScreenState();
}
class _CookApplicationScreenState extends ConsumerState<CookApplicationScreen>{
  static const _moroccanCities = <String>[
    'Casablanca','Rabat','Salé','Temara','Mohammedia','Marrakech','Fes','Tangier',
    'Agadir','Meknes','Oujda','Kenitra','Tetouan','Safi','El Jadida','Beni Mellal',
    'Nador','Settat','Khouribga','Larache','Khemisset','Taza','Essaouira','Ouarzazate',
    'Laayoune','Dakhla','Ifrane','Chefchaouen','Berkane','Tiznit',
  ];
  final _form=GlobalKey<FormState>();
  final _cityFocus=FocusNode();
  final _name=TextEditingController(),_city=TextEditingController(),_address=TextEditingController(),_bio=TextEditingController(),_cuisine=TextEditingController();
  bool _busy=false,_locating=false,_checkingApplication=true,_redirecting=false;
  final Set<String> _selectedCuisines=<String>{};
  static const _cuisineOptions=<String>['Moroccan traditional','Tagines','Couscous','Breakfast & msemen','Pastries & bakery','Desserts','Healthy meals','Soups','Seafood','Grilled dishes','Vegetarian','Street food'];
  double? _latitude,_longitude;
  @override void initState(){super.initState();_loadExistingApplication();}
  Future<void> _loadExistingApplication() async {
    try { await ref.read(sessionProvider.notifier).refreshCookStatus(); }
    catch (_) {}
    if(!mounted)return;
    setState(()=>_checkingApplication=false);
    final status=ref.read(sessionProvider).cookStatus;
    if(status==CookStatus.approved){
      if(_redirecting)return;_redirecting=true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {if(!mounted)return;await ref.read(sessionProvider.notifier).switchRole(AppRole.cook);if(mounted)context.go('/chef/studio');});
    }
  }
  @override void dispose(){_name.dispose();_city.dispose();_cityFocus.dispose();_address.dispose();_bio.dispose();_cuisine.dispose();super.dispose();}

  Future<void> _positionMe() async {
    setState(()=>_locating=true);
    try{
      if(!await Geolocator.isLocationServiceEnabled()) throw StateError('Please enable location services.');
      var permission=await Geolocator.checkPermission();
      if(permission==LocationPermission.denied) permission=await Geolocator.requestPermission();
      if(permission==LocationPermission.denied||permission==LocationPermission.deniedForever) throw StateError('Location permission is required. You can also enter your address manually.');
      final pos=await Geolocator.getCurrentPosition(locationSettings:const LocationSettings(accuracy:LocationAccuracy.best));
      Placemark? p;
      try { final marks=await placemarkFromCoordinates(pos.latitude,pos.longitude); if(marks.isNotEmpty)p=marks.first; } catch (_) {}
      final cityParts=[p?.locality,p?.subAdministrativeArea,p?.administrativeArea].whereType<String>().where((v)=>v.trim().isNotEmpty).toList();
      final city=cityParts.isEmpty?'':cityParts.first;
      final address=[p?.street,p?.subLocality,p?.locality].whereType<String>().where((v)=>v.trim().isNotEmpty).toSet().join(', ');
      if(!mounted)return;
      setState((){
        _latitude=pos.latitude;_longitude=pos.longitude;
        if(city.isNotEmpty){
          var matchedCity=city;
          for(final option in _moroccanCities){
            if(option.toLowerCase()==city.toLowerCase()){matchedCity=option;break;}
          }
          _city.text=matchedCity;
        }
        if(address.isNotEmpty)_address.text=address;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(_tr(context,'Your GPS position was found. Check the address before submitting.','Votre position GPS a été trouvée. Vérifiez l’adresse avant l’envoi.','تم تحديد موقع GPS. تحقق من العنوان قبل الإرسال.'))));
    }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString().replaceFirst('Bad state: ',''))));}
    finally{if(mounted)setState(()=>_locating=false);}
  }

  Future<void> _submit() async {
    if(!_form.currentState!.validate()||_busy)return;
    if(_selectedCuisines.isEmpty){ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(_tr(context,'Select at least one cooking specialty.','Choisissez au moins une spécialité.','اختار على الأقل نوع واحد من الماكلة.'))));return;}
    _cuisine.text=_selectedCuisines.join(', ');
    if(_latitude==null||_longitude==null){ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(_tr(context,'Tap “Position me” to add your kitchen coordinates, or enable location and try again.','Appuyez sur « Me localiser » pour ajouter les coordonnées de votre cuisine.','اضغط على «حدد موقعي» لإضافة إحداثيات المطبخ.'))));return;}
    setState(()=>_busy=true);
    try{
      await ref.read(sessionProvider.notifier).submitCookApplication(
        name:_name.text,neighborhood:_city.text,bio:_bio.text,cuisine:_cuisine.text,
        exactAddress:_address.text,latitude:_latitude!,longitude:_longitude!,
      );
      if(!mounted)return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(_tr(context,'Your kitchen profile was sent for review.','Votre profil cuisine a été envoyé pour examen.','تم إرسال ملف مطبخك للمراجعة.'))));
      context.go('/b/home');
    }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString().replaceFirst('Bad state: ',''))));}
    finally{if(mounted)setState(()=>_busy=false);}
  }

  @override Widget build(BuildContext context){
    final session=ref.watch(sessionProvider);
    if(_checkingApplication)return const Scaffold(body:Center(child:CircularProgressIndicator()));
    if(session.cookStatus==CookStatus.approved)return const Scaffold(body:Center(child:CircularProgressIndicator()));
    if(session.cookStatus==CookStatus.pending)return Scaffold(appBar:AppBar(title:Text(_tr(context,'Application under review','Candidature en cours','الطلب قيد المراجعة'))),body:Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.hourglass_top_rounded,size:54),const SizedBox(height:16),Text(_tr(context,'Your kitchen application is already submitted.','Votre candidature est déjà envoyée.','طلب المطبخ ديالك تصيفط من قبل.'),textAlign:TextAlign.center,style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:8),Text(_tr(context,'You do not need to fill in the form again. We will notify you after the review.','Vous n’avez pas besoin de remplir le formulaire à nouveau.','ما محتاجش تعاود تعمر الاستمارة. غادي نعلموك من بعد المراجعة.'),textAlign:TextAlign.center),const SizedBox(height:20),FilledButton(onPressed:()=>context.go('/b/home'),child:Text(_tr(context,'Back to Koulfdar','Retour à Koulfdar','رجوع لكولفدار')))]))));
    if(!session.signedIn)return Scaffold(appBar:AppBar(title:Text(_tr(context,'Chef application','Candidature cuisinière','طلب الانضمام'))),body:Center(child:FilledButton(onPressed:()=>context.go('/login?next=/cook/apply'),child:Text(_tr(context,'Sign in first','Connectez-vous','سجل الدخول أولا')))));
    return Scaffold(
      appBar:AppBar(
        title:Text(_tr(context,'Become a home chef','Devenir cuisinier','كن طباخاً منزلياً')),
        actions:[Padding(padding:const EdgeInsetsDirectional.only(end:16),child:Center(child:Text('KOULFDAR',style:TextStyle(fontSize:11,fontWeight:FontWeight.w900,letterSpacing:1.2,color:Theme.of(context).colorScheme.primary))))],
      ),
      body:SafeArea(child:Form(key:_form,child:ListView(padding:const EdgeInsets.fromLTRB(18,10,18,32),children:[
        Container(
          padding:const EdgeInsets.all(20),
          decoration:BoxDecoration(
            gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
              colors:[Color(0xFFE76532),Color(0xFF9C4A2D)]),
            borderRadius:BorderRadius.circular(24),
          ),
          child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Row(children:[
              Container(width:54,height:54,decoration:BoxDecoration(color:Colors.white.withValues(alpha:.18),shape:BoxShape.circle),
                child:const Icon(Icons.restaurant_rounded,color:Colors.white,size:28)),
              const Spacer(),
              const Chip(label:Text('CHEF APPLICATION'),backgroundColor:Color(0x33FFFFFF),labelStyle:TextStyle(color:Colors.white,fontSize:9,fontWeight:FontWeight.w900)),
            ]),
            const SizedBox(height:18),
            Text(_tr(context,'Your kitchen deserves to be discovered.','Faites découvrir votre cuisine.','خلي الناس تكتاشف الماكلة ديالك.'),
              style:Theme.of(context).textTheme.headlineSmall?.copyWith(color:Colors.white,fontWeight:FontWeight.w900,height:1.12)),
            const SizedBox(height:8),
            Text(_tr(context,'Create your cook profile, set your kitchen location and tell us what you love to prepare.',
              'Créez votre profil, indiquez votre adresse et présentez votre cuisine.',
              'وجد الملف ديالك، حدد موقع المطبخ وورّينا شنو كتحب تطيب.'),
              style:const TextStyle(color:Colors.white70,height:1.4)),
            const SizedBox(height:16),
            const Row(children:[
              Icon(Icons.check_circle_outline,color:Colors.white,size:16),SizedBox(width:6),
              Text('Local discovery',style:TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.w700)),
              SizedBox(width:14),Icon(Icons.check_circle_outline,color:Colors.white,size:16),SizedBox(width:6),
              Text('Your own menu',style:TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.w700)),
            ]),
          ]),
        ),
        const SizedBox(height:20),
        Row(children:[
          const CircleAvatar(radius:15,child:Text('1')),
          const SizedBox(width:9),
          Expanded(child:Text(_tr(context,'About you','À propos de vous','معلومات عليك'),style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900))),
        ]),
        const SizedBox(height:5),
        Text(_tr(context,'Introduce yourself and the food you make.','Présentez-vous et décrivez votre cuisine.','عرف براسك وبالماكلة اللي كتوجد.'),
          style:TextStyle(color:Theme.of(context).hintColor)),
        const SizedBox(height:16),
        TextFormField(controller:_name,textCapitalization:TextCapitalization.words,decoration:InputDecoration(labelText:_tr(context,'Your full name','Votre nom complet','اسمك الكامل'),prefixIcon:const Icon(Icons.person_outline)),validator:(v)=>v==null||v.trim().length<2?_tr(context,'Enter your name.','Saisissez votre nom.','أدخل اسمك.'):null),
        const SizedBox(height:14),
        Text(_tr(context,'Choose what you love to cook','Choisissez vos spécialités','اختار شنو كتحب تطيب'),style:Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight:FontWeight.w800)),
        const SizedBox(height:8),
        Wrap(spacing:8,runSpacing:8,children:_cuisineOptions.map((option){final selected=_selectedCuisines.contains(option);return FilterChip(selected:selected,label:Text(_cuisineLabel(context,option)),avatar:Icon(selected?Icons.check_circle:Icons.restaurant_menu_outlined,size:17),onSelected:(value)=>setState((){if(value){_selectedCuisines.add(option);}else{_selectedCuisines.remove(option);}_cuisine.text=_selectedCuisines.join(', ');}));}).toList()),
        const SizedBox(height:20),
        Row(children:[
          const CircleAvatar(radius:15,child:Text('2')),
          const SizedBox(width:9),
          Expanded(child:Text(_tr(context,'Your kitchen location','Adresse de la cuisine','موقع المطبخ'),style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900))),
        ]),
        const SizedBox(height:8),
        FilledButton.tonalIcon(onPressed:_locating?null:_positionMe,icon:_locating?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.my_location),label:Text(_tr(context,'Position me','Me localiser','حدد موقعي'))),
        if(_latitude!=null&&_longitude!=null)Padding(padding:const EdgeInsets.only(top:8),child:Text('GPS: '+_latitude!.toStringAsFixed(6)+', '+_longitude!.toStringAsFixed(6),style:Theme.of(context).textTheme.bodySmall)),
        const SizedBox(height:12),
        RawAutocomplete<String>(
          textEditingController:_city,
          focusNode:_cityFocus,
          optionsBuilder:(value){
            final query=value.text.trim().toLowerCase();
            return _moroccanCities.where((city)=>query.isEmpty||city.toLowerCase().contains(query));
          },
          onSelected:(value)=>setState(()=>_city.text=value),
          fieldViewBuilder:(context,controller,focusNode,onSubmitted)=>TextFormField(
            controller:controller,focusNode:focusNode,textCapitalization:TextCapitalization.words,
            decoration:InputDecoration(
              labelText:_tr(context,'City','Ville','المدينة'),
              hintText:_tr(context,'Start typing, e.g. Casablanca','Commencez à écrire, ex. Casablanca','اكتب اسم المدينة، مثلا الدار البيضاء'),
              prefixIcon:const Icon(Icons.location_city),suffixIcon:const Icon(Icons.expand_more)),
            validator:(v)=>v==null||v.trim().length<2
              ?_tr(context,'Choose or enter your city.','Choisissez ou saisissez votre ville.','اختار المدينة أو كتبها.')
              :null,
            onFieldSubmitted:(value)=>onSubmitted(),
          ),
          optionsViewBuilder:(context,onSelected,options)=>Align(
            alignment:Alignment.topLeft,
            child:Material(elevation:6,borderRadius:BorderRadius.circular(14),
              child:ConstrainedBox(constraints:const BoxConstraints(maxHeight:220,maxWidth:420),
                child:ListView(padding:EdgeInsets.zero,shrinkWrap:true,
                  children:options.map((city)=>ListTile(
                    leading:const Icon(Icons.location_city_outlined),title:Text(city),
                    onTap:()=>onSelected(city))).toList()))),
          ),
        ),
        const SizedBox(height:12),
        TextFormField(controller:_address,minLines:2,maxLines:3,decoration:InputDecoration(labelText:_tr(context,'Exact kitchen address','Adresse exacte de la cuisine','العنوان الدقيق للمطبخ'),hintText:_tr(context,'Street, building, floor, apartment…','Rue, immeuble, étage, appartement…','الشارع، المبنى، الطابق، الشقة…'),prefixIcon:const Icon(Icons.home_outlined)),validator:(v)=>v==null||v.trim().length<5?_tr(context,'Enter the exact kitchen address.','Saisissez l’adresse exacte.','أدخل العنوان الدقيق.'):null),
        const SizedBox(height:20),
        Row(children:[
          const CircleAvatar(radius:15,child:Text('3')),
          const SizedBox(width:9),
          Expanded(child:Text(_tr(context,'Your cooking story','Votre histoire culinaire','قصة الطبخ ديالك'),style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900))),
        ]),
        const SizedBox(height:12),
        TextFormField(controller:_bio,minLines:3,maxLines:5,decoration:InputDecoration(labelText:_tr(context,'Tell customers about your cooking','Présentez votre cuisine','حدث الزبائن عن طبخك'),hintText:_tr(context,'Your recipes, experience and what makes your food special…','Vos recettes et votre expérience…','وصفاتك وخبرتك وما يميز طعامك…')),validator:(v)=>v==null||v.trim().length<20?_tr(context,'Write at least 20 characters.','Écrivez au moins 20 caractères.','اكتب 20 حرفا على الأقل.'):null),
        const SizedBox(height:24),
        FilledButton(onPressed:_busy?null:_submit,child:_busy?const SizedBox(width:20,height:20,child:CircularProgressIndicator(strokeWidth:2)):Text(_tr(context,'Submit kitchen for review','Envoyer la cuisine pour validation','إرسال المطبخ للمراجعة'))),
      ]))),
    );
  }
}
