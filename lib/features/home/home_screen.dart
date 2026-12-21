import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/config/app_config.dart';
import '../../core/theme/locale_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/theme_ext.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/widgets/app_image.dart';
import '../../core/utils/localized_text.dart';
import '../../data/models/cook.dart';
import '../../data/models/dish.dart';
import '../../data/models/order.dart';
import '../../data/models/session.dart';
import '../../data/providers/cart_providers.dart';
import '../../data/providers/catalog_providers.dart';
import '../../data/providers/favorites_providers.dart';
import '../../data/providers/orders_providers.dart';
import '../../data/providers/search_providers.dart';
import '../../data/providers/session_providers.dart';
import '../../data/providers/studio_providers.dart';
import '../../data/providers/delivery_address_provider.dart';
import '../chat/order_chat_screen.dart';

String tr(BuildContext c,String en,String fr,String ar){switch(Localizations.localeOf(c).languageCode){case 'fr':return fr;case 'ar':return ar;default:return en;}}
String cat(BuildContext c,DishCategory v){switch(v){case DishCategory.couscous:return tr(c,'Couscous','Couscous','كسكس');case DishCategory.tajine:return tr(c,'Tajine','Tajine','طاجين');case DishCategory.soups:return tr(c,'Soups','Soupes','شوربات');case DishCategory.pastries:return tr(c,'Pastries','Pâtisseries','معجنات');case DishCategory.sweets:return tr(c,'Sweets','Douceurs','حلويات');case DishCategory.drinks:return tr(c,'Drinks','Boissons','مشروبات');case DishCategory.ready:return tr(c,'Ready to eat','Prêt à manger','جاهز للأكل');}}
IconData catIcon(DishCategory v){switch(v){case DishCategory.couscous:return Icons.rice_bowl_rounded;case DishCategory.tajine:return Icons.soup_kitchen_rounded;case DishCategory.soups:return Icons.ramen_dining_rounded;case DishCategory.pastries:return Icons.bakery_dining_rounded;case DishCategory.sweets:return Icons.cake_rounded;case DishCategory.drinks:return Icons.local_cafe_rounded;case DishCategory.ready:return Icons.takeout_dining_rounded;}}


class HomeScreen extends ConsumerStatefulWidget{const HomeScreen({super.key});@override ConsumerState<HomeScreen> createState()=>_HomeScreenState();}
class _HomeScreenState extends ConsumerState<HomeScreen>{
 int tab=0;
 @override void didChangeDependencies(){super.didChangeDependencies();if(ref.read(sessionProvider).role==AppRole.cook){WidgetsBinding.instance.addPostFrameCallback((_) {if(mounted)context.go('/chef/studio');});}}
 @override void initState(){super.initState();Future.microtask(()=>ref.read(deliveryAddressProvider.notifier).loadSaved());}
 void go(int i)=>setState(()=>tab=i);
 void openDish(Dish d)=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>DishPage(dish:d)));
 void openCook(Cook c)=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>CookPage(cook:c)));
 @override Widget build(BuildContext context){
  final cook=ref.watch(sessionProvider).role==AppRole.cook;if(cook)return const Scaffold(body:Center(child:CircularProgressIndicator()));final cart=ref.watch(cartProvider);
  final labels=cook?[tr(context,'Today','Aujourd’hui','اليوم'),tr(context,'Orders','Commandes','الطلبات'),tr(context,'Dishes','Plats','الأطباق'),tr(context,'Earnings','Revenus','الأرباح'),tr(context,'Profile','Profil','الملف')]:[tr(context,'Home','Accueil','الرئيسية'),tr(context,'Explore','Explorer','اكتشف'),tr(context,'Basket','Panier','السلة'),tr(context,'Orders','Commandes','الطلبات'),tr(context,'Profile','Profil','الملف')];
  final icons=cook?[Icons.dashboard_rounded,Icons.receipt_long_rounded,Icons.restaurant_menu_rounded,Icons.payments_rounded,Icons.person_rounded]:[Icons.home_rounded,Icons.explore_rounded,Icons.shopping_basket_rounded,Icons.receipt_long_rounded,Icons.person_rounded];
  final pages=cook?<Widget>[_StudioHome(onBrowse:(){ref.read(sessionProvider.notifier).switchRole(AppRole.buyer);go(0);}),const StudioOrdersPage(),const StudioDishesPage(),const EarningsPage(),ProfilePage(onNavigate:go)]:<Widget>[BuyerHome(onExplore:()=>go(1),onDish:openDish,onCook:openCook),ExplorePage(onDish:openDish),const BasketPage(),const BuyerOrdersPage(),ProfilePage(onNavigate:go)];
  return Scaffold(
    body: SafeArea(child: IndexedStack(index: tab, children: pages)),
    bottomNavigationBar: Container(
      decoration: BoxDecoration(
        color: context.cardColor,
        border: Border(top: BorderSide(color: context.borderColor)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: List<Widget>.generate(5, (i) {
            return Expanded(
              child: InkWell(
                onTap: () => go(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Stack(
                        clipBehavior: Clip.none,
                        children: <Widget>[
                          Icon(icons[i], size: 22, color: tab == i ? Theme.of(context).colorScheme.primary : context.mutedColor),
                          if (!cook && i == 2 && cart.itemCount > 0)
                            Positioned(
                              right: -8,
                              top: -7,
                              child: CircleAvatar(
                                radius: 8,
                                backgroundColor: context.successColor,
                                child: Text(cart.itemCount.toString(), style: const TextStyle(color: Colors.white, fontSize: 9)),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(labels[i], style: TextStyle(fontSize: 10, fontWeight: tab == i ? FontWeight.w800 : FontWeight.w500, color: tab == i ? Theme.of(context).colorScheme.primary : context.mutedColor)),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    ),
  );
 }
}

class BuyerHome extends ConsumerWidget{
 const BuyerHome({required this.onExplore,required this.onDish,required this.onCook});final VoidCallback onExplore;final ValueChanged<Dish> onDish;final ValueChanged<Cook> onCook;
 @override Widget build(BuildContext context,WidgetRef ref){
  final async=ref.watch(catalogProvider);final locale=ref.watch(localeProvider)??Localizations.localeOf(context);
  return async.when(loading:()=>const LoadingView(),error:(e,s)=>RetryView(onRetry:()=>ref.invalidate(catalogProvider)),data:(catalog){
   final dishes=catalog.dishes.where((d)=>d.isActive&&d.availableToday&&!d.soldOut).toList();final address=ref.watch(deliveryAddressProvider);final radius=address.radiusKm;final cooks=catalog.cooks.where((c)=>!c.isPaused&&(address.latitude==null||c.distanceKm<=radius)).toList();
   return CustomScrollView(slivers:[
    SliverPadding(padding:const EdgeInsets.fromLTRB(20,18,20,0),sliver:SliverToBoxAdapter(child:Row(children:[Text('koulfdar',style:Theme.of(context).textTheme.headlineSmall?.copyWith(color:context.tileBlue,fontWeight:FontWeight.w900,letterSpacing:-1)),const Spacer(),Consumer(builder:(context,ref,_) {final address=ref.watch(deliveryAddressProvider);return InkWell(borderRadius:BorderRadius.circular(24),onTap:()=>showAddressPicker(context,ref),child:Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:9),decoration:BoxDecoration(color:context.softFill,borderRadius:BorderRadius.circular(24)),child:Row(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.location_on_outlined,color:context.tileBlue,size:16),const SizedBox(width:5),ConstrainedBox(constraints:const BoxConstraints(maxWidth:150),child:Text(address.selected.label,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:12,fontWeight:FontWeight.w700))),const SizedBox(width:4),const Icon(Icons.keyboard_arrow_down_rounded,size:16)])));})]))),
    SliverPadding(padding:const EdgeInsets.fromLTRB(20,25,20,0),sliver:SliverToBoxAdapter(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(tr(context,'Salam, welcome home','Salam, bienvenue chez vous','سلام، مرحبا بيك'),style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.w900)),const SizedBox(height:5),Text(tr(context,'A good meal is closer than you think.','Un bon repas est plus proche que vous ne le pensez.','الماكلة الزوينة قريبة ليك.'),style:TextStyle(color:context.mutedColor)),const SizedBox(height:18),InkWell(onTap:onExplore,borderRadius:BorderRadius.circular(16),child:Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:context.cardColor,borderRadius:BorderRadius.circular(16),border:Border.all(color:context.borderColor)),child:Row(children:[Icon(Icons.search_rounded,color:context.mutedColor),const SizedBox(width:10),Expanded(child:Text(tr(context,'Search dishes and cooks…','Chercher un plat ou une cuisinière…','قلب على طبق ولا طباخة…'),style:TextStyle(color:context.mutedColor))),Icon(Icons.tune_rounded,color:context.tileBlue)])))]))),
    SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      sliver: SliverToBoxAdapter(
        child: InkWell(
          onTap: onExplore,
          borderRadius: BorderRadius.circular(26),
          child: Container(
            height: 224,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: const Color(0xFF6A3A25),
              borderRadius: BorderRadius.circular(26),
              boxShadow: const [
                BoxShadow(color: Color(0x241E130D), blurRadius: 22, offset: Offset(0, 10)),
              ],
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  'https://upload.wikimedia.org/wikipedia/commons/0/09/Moroccan_tajine.jpg',
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  errorBuilder: (_, __, ___) => Container(
                    color: const Color(0xFF9B5735),
                    child: const Icon(Icons.restaurant_rounded, color: Colors.white54, size: 76),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        const Color(0xE51B120D),
                        const Color(0xA61B120D),
                        Colors.transparent,
                      ],
                      stops: const [0, .58, 1],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 20, 18),
                  child: SizedBox(
                    width: 235,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Text(
                            tr(context, 'A TASTE OF MOROCCO', 'LE GOÛT DU MAROC', 'نكهة المغرب'),
                            style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.1),
                          ),
                        ),
                        const SizedBox(height: 13),
                        Text(
                          tr(context, 'Made slowly. Shared warmly.', 'Cuisiné avec patience. Partagé avec amour.', 'مطيب بالمهل، ومتقاسم بالمحبة.'),
                          style: const TextStyle(color: Colors.white, fontSize: 23, height: 1.12, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 9),
                        Text(
                          tr(context, 'Discover homemade dishes from cooks near you.', 'Découvrez les plats maison des cuisinières près de vous.', 'اكتشف ماكلة الدار من طباخين قراب ليك.'),
                          style: const TextStyle(color: Colors.white70, fontSize: 11, height: 1.4),
                        ),
                        const SizedBox(height: 13),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(tr(context, 'Explore dishes', 'Découvrir les plats', 'اكتشف الأطباق'), style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
                            const SizedBox(width: 6),
                            const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 15),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    SliverToBoxAdapter(child:SectionTitle(title:tr(context,'What are you craving?','De quoi avez-vous envie ?','شنو كتشهي؟'),action:tr(context,'See all','Tout voir','شوف الكل'),onTap:onExplore)),
    SliverToBoxAdapter(child:SizedBox(height:94,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:20),children:DishCategory.values.map((c)=>Padding(padding:const EdgeInsetsDirectional.only(end:9),child:InkWell(onTap:(){ref.read(searchFiltersProvider.notifier).setCategory(c);onExplore();},child:Container(width:100,decoration:BoxDecoration(color:context.cardColor,borderRadius:BorderRadius.circular(17),border:Border.all(color:context.borderColor)),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(catIcon(c),color:context.tileBlue,size:24),const SizedBox(height:7),Text(cat(context,c),style:const TextStyle(fontSize:11,fontWeight:FontWeight.w700))]))))).toList()))),
    if(dishes.isEmpty&&cooks.isEmpty)SliverPadding(padding:const EdgeInsets.fromLTRB(20,10,20,18),sliver:SliverToBoxAdapter(child:EmptyView(title:address.latitude==null?tr(context,'No published cooks yet','Aucun cuisinier publié','مازال ما كاين حتى طباخ منشور'):tr(context,'No cooks within','Aucun cuisinier dans un rayon de','ما كاين حتى طباخ فحدود')+' ${radius.round()} km',subtitle:tr(context,'Real cook profiles and menus will appear here after their applications are approved and their dishes are published.','Les vrais profils et menus apparaîtront après validation des candidatures et publication des plats.','الملفات والقوائم الحقيقية غادي يبانوا من بعد قبول طلبات الطباخين ونشر الأطباق.'),icon:Icons.soup_kitchen_outlined))),
    if(dishes.isNotEmpty)...<Widget>[
      SliverToBoxAdapter(child:SectionTitle(title:tr(context,'Cooking today near you','Ça cuisine près de chez vous','كيطيبو اليوم حداك'),action:tr(context,'Explore','Explorer','اكتشف'),onTap:onExplore)),
      SliverToBoxAdapter(child:SizedBox(height:276,child:ListView.separated(padding:const EdgeInsets.symmetric(horizontal:20),scrollDirection:Axis.horizontal,itemCount:dishes.length,separatorBuilder:(_,__)=>const SizedBox(width:14),itemBuilder:(c,i)=>DishCard(dish:dishes[i],cook:catalog.cook(dishes[i].cookId),onTap:()=>onDish(dishes[i]))))),
    ],
    if(cooks.isNotEmpty)...<Widget>[
      SliverToBoxAdapter(child:SectionTitle(title:tr(context,'Made with care, close to home','Du fait maison, tout près','ماكلة الدار، قريبة ليك'),action:tr(context,'Explore','Explorer','اكتشف'),onTap:onExplore)),
      SliverToBoxAdapter(child:SizedBox(height:126,child:ListView.separated(padding:const EdgeInsets.symmetric(horizontal:20),scrollDirection:Axis.horizontal,itemCount:cooks.length,separatorBuilder:(_,__)=>const SizedBox(width:18),itemBuilder:(c,i)=>InkWell(onTap:()=>onCook(cooks[i]),child:SizedBox(width:80,child:Column(children:[CircleAvatar(radius:31,backgroundImage:NetworkImage(cooks[i].avatarUrl)),const SizedBox(height:6),Text(cooks[i].name.of(locale),maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w800)),Text('★ '+cooks[i].ratingAvg.toStringAsFixed(1),style:TextStyle(fontSize:11,color:context.mutedColor))])))))),
    ],
    if(AppConfig.seasonalBannerEnabled)SliverPadding(padding:const EdgeInsets.all(20),sliver:SliverToBoxAdapter(child:Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFE76532),Color(0xFF747A3D)]),borderRadius:BorderRadius.circular(22)),child:Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(tr(context,'A taste of home','Un goût de chez soi','ذوق الدار'),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:19)),const SizedBox(height:5),Text(tr(context,'Made with love, shared with neighbors.','Préparé avec amour, partagé entre voisins.','موجد بالمحبة ومتقاسم مع الجيران.'),style:const TextStyle(color:Colors.white70))])),const Icon(Icons.restaurant_rounded,color:Color(0xFFFFF1E7),size:42)])))),
    if(dishes.isNotEmpty)...<Widget>[
      SliverToBoxAdapter(child:SectionTitle(title:tr(context,'New this week','Nouveautés','جديد هاد السيمانة'),action:tr(context,'See all','Tout voir','شوف الكل'),onTap:onExplore)),
      SliverPadding(padding:const EdgeInsets.fromLTRB(20,0,20,30),sliver:SliverGrid(delegate:SliverChildBuilderDelegate((c,i)=>DishCard(dish:dishes[i],cook:catalog.cook(dishes[i].cookId),onTap:()=>onDish(dishes[i]),compact:true),childCount:dishes.length.clamp(0,6).toInt()),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,crossAxisSpacing:12,mainAxisSpacing:12,childAspectRatio:.72))),
    ],
   ]);
  });
 }
}

class ExplorePage extends ConsumerStatefulWidget{const ExplorePage({required this.onDish});final ValueChanged<Dish> onDish;@override ConsumerState<ExplorePage> createState()=>_ExplorePageState();}
class _ExplorePageState extends ConsumerState<ExplorePage>{final controller=TextEditingController();bool ramadanOnly=false,breakfastOnly=false;@override void dispose(){controller.dispose();super.dispose();}
 @override Widget build(BuildContext context){final data=ref.watch(catalogProvider);final query=ref.watch(searchQueryProvider);final filters=ref.watch(searchFiltersProvider);final locale=ref.watch(localeProvider)??Localizations.localeOf(context);if(controller.text!=query)controller.value=TextEditingValue(text:query,selection:TextSelection.collapsed(offset:query.length));
 return data.when(loading:()=>const LoadingView(),error:(e,s)=>RetryView(onRetry:()=>ref.invalidate(catalogProvider)),data:(catalog){final results=searchDishes(catalog,query,filters,locale).where((d)=>(!ramadanOnly||d.isRamadanSpecial)&&(!breakfastOnly||d.isBreakfast)).toList();return CustomScrollView(slivers:[
 SliverPadding(padding:const EdgeInsets.fromLTRB(20,22,20,12),sliver:SliverToBoxAdapter(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(tr(context,'Explore','Explorer','اكتشف'),style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w900)),const SizedBox(height:14),TextField(controller:controller,onChanged:(v)=>ref.read(searchQueryProvider.notifier).set(v),decoration:InputDecoration(prefixIcon:const Icon(Icons.search_rounded),hintText:tr(context,'Search dishes or cooks','Chercher un plat ou une cuisinière','قلب على طبق ولا طباخة'))),const SizedBox(height:10),SizedBox(height:40,child:ListView(scrollDirection:Axis.horizontal,children:[ChoiceChip(label:Text(tr(context,'All','Tout','الكل')),selected:filters.category==null,onSelected:(_)=>ref.read(searchFiltersProvider.notifier).setCategory(null)),...DishCategory.values.map((c)=>Padding(padding:const EdgeInsetsDirectional.only(start:7),child:ChoiceChip(label:Text(cat(context,c)),selected:filters.category==c,onSelected:(_)=>ref.read(searchFiltersProvider.notifier).setCategory(c))))])),const SizedBox(height:8),Wrap(spacing:7,children:[FilterChip(label:Text(tr(context,'Ramadan menu','Menu Ramadan','قائمة رمضان')),selected:ramadanOnly,onSelected:(v)=>setState(()=>ramadanOnly=v)),FilterChip(label:Text(tr(context,'Breakfast','Petit-déjeuner','الفطور')),selected:breakfastOnly,onSelected:(v)=>setState(()=>breakfastOnly=v))]),Row(children:[Expanded(child:Text(results.length.toString()+' '+tr(context,'dishes nearby','plats à proximité','أطباق قريبة'),style:TextStyle(color:context.mutedColor))),TextButton.icon(onPressed:()=>showFilters(context,ref),icon:const Icon(Icons.tune_rounded),label:Text(tr(context,'Filters','Filtres','تصفية')))] )]))),
 SliverToBoxAdapter(child:Builder(builder:(context){final address=ref.watch(deliveryAddressProvider);final radius=address.radiusKm;final nearby=catalog.cooks.where((cook)=>!cook.isPaused&&(address.latitude==null||cook.distanceKm<=radius)&&(query.trim().isEmpty||cook.name.of(locale).toLowerCase().contains(query.trim().toLowerCase())||cook.neighborhood.of(locale).toLowerCase().contains(query.trim().toLowerCase()))).toList();if(nearby.isEmpty)return const SizedBox.shrink();return Padding(padding:const EdgeInsets.fromLTRB(20,4,20,14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Expanded(child:Text(address.latitude==null?tr(context,'Published home cooks','Cuisiniers à domicile','طباخين الدار'):tr(context,'Home cooks within','Cuisiniers dans un rayon de','طباخين فحدود')+' '+radius.round().toString()+' km',style:Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight:FontWeight.w900))),Text(nearby.length.toString(),style:TextStyle(color:context.mutedColor))]),const SizedBox(height:10),...nearby.map((cook)=>Padding(padding:const EdgeInsets.only(bottom:8),child:InkWell(borderRadius:BorderRadius.circular(16),onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>CookPage(cook:cook))),child:CookMini(cook:cook))))]));})),
 if(results.isEmpty)SliverFillRemaining(hasScrollBody:false,child:EmptyView(title:catalog.dishes.isEmpty?tr(context,'No published dishes yet','Aucun plat publié','مازال ما كاين حتى طبق منشور'):tr(context,'No dishes found','Aucun plat trouvé','ما لقينا حتى طبق'),subtitle:catalog.dishes.isEmpty?tr(context,'Published menus from approved home cooks will appear here.','Les menus des cuisiniers validés apparaîtront ici.','القوائم ديال الطباخين المقبولين غادي يبانوا هنا.'):tr(context,'Try another search or clear filters.','Essayez une autre recherche ou réinitialisez les filtres.','جرب بحث آخر ولا حيد التصفية.'),icon:Icons.search_off_rounded))
 else SliverPadding(padding:const EdgeInsets.fromLTRB(20,0,20,30),sliver:SliverGrid(delegate:SliverChildBuilderDelegate((c,i)=>DishCard(dish:results[i],cook:catalog.cook(results[i].cookId),onTap:()=>widget.onDish(results[i]),compact:true),childCount:results.length),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,crossAxisSpacing:12,mainAxisSpacing:12,childAspectRatio:.72)))
 ]);});}
}

class DishPage extends ConsumerStatefulWidget{const DishPage({required this.dish});final Dish dish;@override ConsumerState<DishPage> createState()=>_DishPageState();}
class _DishPageState extends ConsumerState<DishPage>{int qty=1;String portionKey='regular';final Set<String> selectedExtras=<String>{};String? selectedCombo;@override void initState(){super.initState();if(widget.dish.portionPrices.isNotEmpty)portionKey=widget.dish.portionPrices.keys.first;}@override Widget build(BuildContext context){final d=widget.dish;final locale=ref.watch(localeProvider)??Localizations.localeOf(context);final cook=ref.watch(catalogProvider).valueOrNull?.cook(d.cookId);final saved=ref.watch(favoriteDishesProvider).contains(d.id);
 return Scaffold(body:CustomScrollView(slivers:[SliverAppBar(expandedHeight:280,pinned:true,leading:IconButton.filledTonal(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back_rounded)),actions:[IconButton.filledTonal(onPressed:()=>ref.read(favoriteDishesProvider.notifier).toggle(d.id),icon:Icon(saved?Icons.favorite_rounded:Icons.favorite_border_rounded,color:saved?Colors.red:null)),const SizedBox(width:8)],flexibleSpace:FlexibleSpaceBar(background:AppImage(url:d.cover))),SliverPadding(padding:const EdgeInsets.fromLTRB(20,22,20,100),sliver:SliverList(delegate:SliverChildListDelegate([Text(cat(context,d.category).toUpperCase(),style:TextStyle(color:context.tileBlue,fontWeight:FontWeight.w900)),const SizedBox(height:8),Text(d.title.of(locale),style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.w900)),const SizedBox(height:8),Text((d.portionPrices.isEmpty?d.price:d.portionPrices[portionKey]??d.price).toString()+' MAD',style:TextStyle(color:context.inkPrimary,fontWeight:FontWeight.w900,fontSize:23)),
if(d.portionPrices.isNotEmpty)...[const SizedBox(height:10),Text(tr(context,'Choose a portion','Choisissez une portion','اختار حجم الحصة'),style:Theme.of(context).textTheme.titleMedium),Wrap(spacing:8,children:d.portionPrices.entries.map((entry)=>ChoiceChip(label:Text('${entry.key} · ${entry.value} MAD'),selected:portionKey==entry.key,onSelected:(_)=>setState(()=>portionKey=entry.key))).toList())],
if(d.extras.isNotEmpty)...[const SizedBox(height:12),Text(tr(context,'Choose extras','Choisissez des suppléments','اختار الإضافات'),style:Theme.of(context).textTheme.titleMedium),...d.extras.map((e){final name=e['name'].toString();final price=(e['price'] as num?)?.round()??0;return CheckboxListTile(dense:true,contentPadding:EdgeInsets.zero,value:selectedExtras.contains(name),title:Text(name),subtitle:Text('+$price MAD'),onChanged:(v)=>setState((){if(v==true){selectedExtras.add(name);}else{selectedExtras.remove(name);}}));})],
if(d.combos.isNotEmpty)...[const SizedBox(height:12),Text(tr(context,'Choose a combo','Choisissez un menu','اختار وجبة مركبة'),style:Theme.of(context).textTheme.titleMedium),...d.combos.map((e){final name=e['name'].toString();final price=(e['price'] as num?)?.round()??0;return RadioListTile<String>(dense:true,contentPadding:EdgeInsets.zero,value:name,groupValue:selectedCombo,title:Text(name),subtitle:Text('$price MAD'),onChanged:(v)=>setState(()=>selectedCombo=v));})],
if(d.isRamadanSpecial||d.isBreakfast||d.familyFriendly)...[const SizedBox(height:10),Wrap(spacing:6,children:[if(d.isRamadanSpecial)Chip(label:Text(tr(context,'Ramadan special','Spécial Ramadan','عرض رمضان'))),if(d.isBreakfast)Chip(label:Text(tr(context,'Breakfast','Petit-déjeuner','الفطور'))),if(d.familyFriendly)Chip(label:Text(tr(context,'Family size','Format familial','حجم عائلي')))])],const SizedBox(height:14),Text(d.description.of(locale),style:Theme.of(context).textTheme.bodyLarge?.copyWith(height:1.5)),const SizedBox(height:18),InfoLine(icon:Icons.star_rounded,label:tr(context,'Rating','Note','التقييم'),value:d.ratingAvg.toStringAsFixed(1)),InfoLine(icon:Icons.schedule_rounded,label:tr(context,'Preparation','Préparation','التحضير'),value:d.prepMinutes.toString()+' min'),InfoLine(icon:Icons.people_outline_rounded,label:tr(context,'Portions','Portions','الحصص'),value:d.portions.toString()),const SizedBox(height:16),Text(tr(context,'Ingredients','Ingrédients','المكونات'),style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:7),Text(d.ingredients.of(locale),style:TextStyle(color:context.mutedColor,height:1.5)),if(d.tags.isNotEmpty)...[const SizedBox(height:12),Text(tr(context,'Allergens and dietary notes','Allergènes et informations alimentaires','مسببات الحساسية والمعلومات الغذائية'),style:Theme.of(context).textTheme.titleMedium),Wrap(spacing:6,runSpacing:4,children:d.tags.map((tag)=>Chip(label:Text(switch(tag){DietaryTag.vegetarian=>tr(context,'Vegetarian','Végétarien','نباتي'),DietaryTag.vegan=>tr(context,'Vegan','Végétalien','نباتي صرف'),DietaryTag.nuts=>tr(context,'Contains nuts','Contient des noix','يحتوي على المكسرات'),DietaryTag.gluten=>tr(context,'Contains gluten','Contient du gluten','يحتوي على الغلوتين'),DietaryTag.dairy=>tr(context,'Contains dairy','Contient des produits laitiers','يحتوي على الحليب'),DietaryTag.eggs=>tr(context,'Contains eggs','Contient des œufs','يحتوي على البيض'),DietaryTag.spicy=>tr(context,'Spicy','Épicé','حار')}))).toList())],if(cook!=null)...[const SizedBox(height:22),Text(tr(context,'Made by','Préparé par','من تحضير'),style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:10),CookMini(cook:cook)]])))]),
 bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(14),child:Row(children:[QuantityStepper(value:qty,onChanged:(v)=>setState(()=>qty=v)),const SizedBox(width:10),Expanded(child:ElevatedButton(onPressed:d.soldOut?null:(){final matchingCombos=d.combos.where((e)=>e['name'].toString()==selectedCombo).toList();final combo=matchingCombos.isEmpty?null:matchingCombos.first;final extraTotal=d.extras.where((e)=>selectedExtras.contains(e['name'].toString())).fold<int>(0,(sum,e)=>sum+((e['price'] as num?)?.round()??0));final selectedPrice=(combo==null?(d.portionPrices[portionKey]??d.price):((combo['price'] as num?)?.round()??d.price))+extraTotal;final result=ref.read(cartProvider.notifier).add(d,qty,portionKey:portionKey+(selectedCombo==null?'':' + $selectedCombo')+(selectedExtras.isEmpty?'':' + extras'),unitPrice:selectedPrice);if(result==CartAddResult.differentCook){showDialog<void>(context:context,builder:(dc)=>AlertDialog(title:Text(tr(context,'Replace basket?','Remplacer le panier ?','تبدل السلة؟')),content:Text(tr(context,'Your basket contains food from another cook.','Votre panier contient des plats d’une autre cuisinière.','السلة فيها ماكلة من طباخة أخرى.')),actions:[TextButton(onPressed:()=>Navigator.pop(dc),child:Text(tr(context,'Keep it','Garder','خليها'))),ElevatedButton(onPressed:(){ref.read(cartProvider.notifier).replaceWith(d,qty,portionKey:portionKey,unitPrice:selectedPrice);Navigator.pop(dc);Navigator.pop(context);},child:Text(tr(context,'Replace','Remplacer','بدل')))]));}else{ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(tr(context,'Added to basket','Ajouté au panier','تزاد للسلة'))));Navigator.pop(context);}},child:Text(tr(context,'Add to basket','Ajouter au panier','زيد للسلة'))))]))));
 }}
class CookPage extends ConsumerWidget{const CookPage({required this.cook});final Cook cook;@override Widget build(BuildContext context,WidgetRef ref){final locale=ref.watch(localeProvider)??Localizations.localeOf(context);final catalog=ref.watch(catalogProvider).valueOrNull;final dishes=catalog?.dishesOf(cook.id)??[];final reviews=catalog?.reviewsOf(cook.id)??[];return Scaffold(appBar:AppBar(title:Text(cook.name.of(locale))),body:ListView(padding:const EdgeInsets.all(20),children:[ClipRRect(borderRadius:BorderRadius.circular(22),child:SizedBox(height:210,child:Stack(fit:StackFit.expand,children:[AppImage(url:cook.kitchenPhotos.isNotEmpty?cook.kitchenPhotos.first:cook.avatarUrl),Align(alignment:Alignment.bottomLeft,child:Container(height:85,decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Colors.transparent,Colors.black87])))),Positioned(left:16,bottom:15,child:Row(children:[CircleAvatar(radius:27,backgroundImage:NetworkImage(cook.avatarUrl)),const SizedBox(width:10),Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(cook.name.of(locale),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900)),Text(cook.neighborhood.of(locale),style:const TextStyle(color:Colors.white70))])]))]))),const SizedBox(height:18),Row(children:[Stat(value:cook.ratingAvg.toStringAsFixed(1),label:'Rating'),Stat(value:cook.ordersCompleted.toString(),label:'Orders'),Stat(value:cook.yearsCooking.toString(),label:'Years cooking')]),const SizedBox(height:18),Text(cook.bio.of(locale)),if(reviews.isNotEmpty)...[const SizedBox(height:22),Text(tr(context,'Customer reviews','Avis clients','آراء الزبائن'),style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:8),...reviews.take(8).map((review)=>Container(margin:const EdgeInsets.only(bottom:8),padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:context.cardColor,borderRadius:BorderRadius.circular(14),border:Border.all(color:context.borderColor)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Text(review.author,style:const TextStyle(fontWeight:FontWeight.w800)),const Spacer(),Text('★ '+review.rating.toString()+'/5',style:TextStyle(color:context.tileBlue,fontWeight:FontWeight.w900))]),if(review.comment.isNotEmpty)...[const SizedBox(height:5),Text(review.comment,style:TextStyle(color:context.mutedColor))]])))],const SizedBox(height:22),Text(tr(context,'Her menu','Son menu','القائمة ديالها'),style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:10),...dishes.map((d)=>Padding(padding:const EdgeInsets.only(bottom:10),child:DishRow(dish:d))) ]));}}
class BasketPage extends ConsumerWidget{
 const BasketPage();
 @override Widget build(BuildContext context,WidgetRef ref){
  final cart=ref.watch(cartProvider);final catalog=ref.watch(catalogProvider).valueOrNull;final cook=catalog?.cook(cart.cookId??'');
  if(cart.isEmpty)return PageFrame(title:tr(context,'Your basket','Votre panier','السلة ديالك'),child:EmptyView(title:tr(context,'Your basket is waiting','Votre panier vous attend','السلة كتسناك'),subtitle:tr(context,'Add a homemade dish to get started.','Ajoutez un plat fait maison pour commencer.','زيد طبق ديال الدار باش تبدا.'),icon:Icons.shopping_basket_outlined));
  final deliveryFee=cart.fulfillment==Fulfillment.delivery?(cook?.deliveryFee??10):0;
  return PageFrame(title:tr(context,'Your basket','Votre panier','السلة ديالك'),child:ListView(padding:const EdgeInsets.all(18),children:[
   ...cart.lines.map((line)=>Padding(padding:const EdgeInsets.only(bottom:10),child:Container(padding:const EdgeInsets.all(10),decoration:BoxDecoration(color:context.cardColor,borderRadius:BorderRadius.circular(16),border:Border.all(color:context.borderColor)),child:Row(children:[ClipRRect(borderRadius:BorderRadius.circular(10),child:AppImage(url:line.dish.cover,width:68,height:68)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(line.dish.title.of(Localizations.localeOf(context)),style:const TextStyle(fontWeight:FontWeight.w800)),Text(line.portionKey=='regular'?'':line.portionKey,style:TextStyle(fontSize:11,color:context.mutedColor)),Text(line.total.toString()+' MAD',style:TextStyle(color:context.inkPrimary,fontWeight:FontWeight.w900))])),IconButton(onPressed:()=>ref.read(cartProvider.notifier).setQty(line.dish.id,line.qty-1,portionKey:line.portionKey),icon:const Icon(Icons.remove_circle_outline)),Text(line.qty.toString()),IconButton(onPressed:()=>ref.read(cartProvider.notifier).setQty(line.dish.id,line.qty+1,portionKey:line.portionKey),icon:const Icon(Icons.add_circle_outline))])))),
   const SizedBox(height:12),Text(tr(context,'How would you like it?','Comment le recevoir ?','كيفاش بغيتي توصلك؟'),style:Theme.of(context).textTheme.titleLarge),
   SegmentedButton<Fulfillment>(segments:[ButtonSegment(value:Fulfillment.pickup,label:Text(tr(context,'Pickup','À emporter','استلام')),icon:const Icon(Icons.storefront_outlined)),ButtonSegment(value:Fulfillment.delivery,label:Text(tr(context,'Delivery','Livraison','توصيل')),icon:const Icon(Icons.delivery_dining_rounded))],selected:{cart.fulfillment},onSelectionChanged:(v)=>ref.read(cartProvider.notifier).setFulfillment(v.first)),
   if(cart.lines.any((line)=>line.dish.mode==AvailabilityMode.preorder))...[
     ListTile(leading:const Icon(Icons.event_available),title:Text(tr(context,'Pre-order date','Date de précommande','تاريخ الطلب المسبق')),subtitle:Text(cart.time==null?tr(context,'Choose when you need your meal','Choisissez la date souhaitée','اختار نهار اللي بغيتي توصلك فيه'):MaterialLocalizations.of(context).formatMediumDate(cart.time!)),trailing:const Icon(Icons.calendar_month),onTap:() async {final now=DateTime.now();final date=await showDatePicker(context:context,initialDate:cart.time??now.add(const Duration(days:1)),firstDate:now, lastDate:now.add(const Duration(days:90)));if(date!=null)ref.read(cartProvider.notifier).setTime(DateTime(date.year,date.month,date.day,12));}),
     const SizedBox(height:8),
   ],
   if(cart.fulfillment==Fulfillment.delivery)...[TextFormField(initialValue:cart.address,decoration:InputDecoration(labelText:tr(context,'Delivery address','Adresse de livraison','عنوان التوصيل'),hintText:tr(context,'Street, building, floor and neighborhood','Rue, immeuble, étage et quartier','الزنقة، العمارة، الطابق والحي'),prefixIcon:const Icon(Icons.location_on_outlined)),onChanged:ref.read(cartProvider.notifier).setAddress),const SizedBox(height:12)],
   if(cart.promoCode.isNotEmpty)ListTile(leading:const Icon(Icons.local_offer_outlined),title:Text(cart.promoCode),subtitle:Text(tr(context,'Promotion applied','Promotion appliquée','تم تطبيق العرض')),trailing:Text('-${cart.discountAmount} MAD')),
   Align(alignment:AlignmentDirectional.centerStart,child:TextButton.icon(onPressed:()=>_applyPromotion(context,ref),icon:const Icon(Icons.discount_outlined),label:Text(tr(context,'Apply promotion code','Appliquer un code promo','استعمل كود تخفيض')))),
   const SizedBox(height:14),TextField(decoration:InputDecoration(labelText:tr(context,'Note for the cook','Note pour la cuisinière','ملاحظة للطباخة')),onChanged:ref.read(cartProvider.notifier).setNote),
   Container(margin:const EdgeInsets.only(top:14),padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:context.softFill,borderRadius:BorderRadius.circular(14),border:Border.all(color:context.borderColor)),child:Row(children:[Icon(Icons.payments_outlined,color:context.tileBlue),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(tr(context,'Cash on delivery','Paiement à la livraison','الدفع عند الاستلام'),style:const TextStyle(fontWeight:FontWeight.w900)),Text(tr(context,'Pay the cook in cash when you receive your order. Online payment is not available.','Payez la cuisinière en espèces à la réception. Le paiement en ligne n’est pas disponible.','خلص الطباخة نقداً ملي توصلك الطلبية. الدفع الإلكتروني غير متاح.'),style:TextStyle(fontSize:12,color:context.mutedColor))]))])),
   const SizedBox(height:20),Row(children:[Expanded(child:Text(tr(context,'Total','Total','المجموع'),style:Theme.of(context).textTheme.titleLarge)),Text((cart.subtotal+deliveryFee-cart.discountAmount).clamp(0,1<<31).toString()+' MAD',style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900,color:context.inkPrimary))]),
   const SizedBox(height:14),SizedBox(width:double.infinity,child:ElevatedButton(onPressed:(cart.fulfillment==Fulfillment.delivery&&cart.address.trim().isEmpty)|| (cart.lines.any((line)=>line.dish.mode==AvailabilityMode.preorder)&&cart.time==null)?null:()=>_placeOrder(context,ref,cart,cook),child:Text(tr(context,'Confirm order · Cash on delivery','Confirmer · Paiement à la livraison','أكد الطلب · الدفع عند الاستلام')))),
  ]));
 }
}
Future<void> _placeOrder(BuildContext context,WidgetRef ref,Cart cart,Cook? cook) async {
 if(cook==null)return;
 final session=ref.read(sessionProvider);
 if(!session.signedIn){
  showDialog<void>(context:context,builder:(d)=>AlertDialog(
   title:Text(tr(context,'Create an account to order','Connectez-vous pour commander','دخل باش تطلب')),
   content:Text(tr(context,'You can browse as a guest. Sign in with your phone number when you are ready to place an order.','Vous pouvez explorer en invité. Connectez-vous avec votre téléphone pour commander.','تقدر تتصفح كضيف. دخل برقم الهاتف ديالك ملي تبغي تطلب.')),
   actions:[
    TextButton(onPressed:()=>Navigator.pop(d),child:Text(tr(context,'Not now','Plus tard','من بعد'))),
    ElevatedButton(onPressed:(){Navigator.pop(d);signIn(context,ref);},child:Text(tr(context,'Sign in','Connexion','دخول')))
   ],
  ));
  return;
 }
 try {
  await ref.read(ordersProvider.notifier).place(
   cart:cart,
   cook:cook,
   buyerName:session.name.isEmpty?session.phone:session.name,
  );
  ref.read(cartProvider.notifier).clear();
  if(!context.mounted)return;
  showDialog<void>(context:context,builder:(d)=>AlertDialog(
   icon:const Icon(Icons.check_circle_rounded,color:Colors.green,size:46),
   title:Text(tr(context,'Request sent!','Demande envoyée !','تصيفط الطلب!')),
   content:Text(tr(context,'The cook will confirm your order soon.','La cuisinière confirmera bientôt votre commande.','الطباخة غادي تأكد الطلب ديالك قريب.')),
   actions:[ElevatedButton(onPressed:()=>Navigator.pop(d),child:Text(tr(context,'Done','Terminé','واخا')))],
  ));
 } catch(error) {
  if(!context.mounted)return;
  ScaffoldMessenger.of(context).showSnackBar(
   SnackBar(content:Text(error.toString().replaceFirst('Bad state: ',''))),
  );
 }
}

class BuyerOrdersPage extends ConsumerWidget{const BuyerOrdersPage();@override Widget build(BuildContext context,WidgetRef ref){final orders=ref.watch(buyerOrdersProvider);return PageFrame(title:tr(context,'My orders','Mes commandes','طلباتي'),child:orders.isEmpty?EmptyView(title:tr(context,'Your table is waiting','Votre table vous attend','الطابلة كتسناك'),subtitle:tr(context,'Your orders will appear here.','Vos commandes apparaîtront ici.','الطلبات ديالك غادي يبانوا هنا.'),icon:Icons.receipt_long_rounded):ListView.separated(padding:const EdgeInsets.all(18),itemCount:orders.length,separatorBuilder:(_,__)=>const SizedBox(height:10),itemBuilder:(c,i)=>OrderTile(order:orders[i])));}}
class SavedPage extends ConsumerWidget{const SavedPage();@override Widget build(BuildContext context,WidgetRef ref){final ids=ref.watch(favoriteDishesProvider);final data=ref.watch(catalogProvider);return PageFrame(title:tr(context,'Saved dishes','Plats favoris','الأطباق المفضلة'),child:data.when(loading:()=>const LoadingView(),error:(e,s)=>RetryView(onRetry:()=>ref.invalidate(catalogProvider)),data:(c){final ds=c.dishes.where((d)=>ids.contains(d.id)).toList();return ds.isEmpty?EmptyView(title:tr(context,'Save your favorites','Gardez vos favoris','حفظ المفضلة'),subtitle:tr(context,'Tap the heart on a dish to save it.','Touchez le cœur d’un plat pour le retrouver ici.','ضغط على القلب باش تحفظ الطبق.'),icon:Icons.favorite_border_rounded):ListView.separated(padding:const EdgeInsets.all(18),itemCount:ds.length,separatorBuilder:(_,__)=>const SizedBox(height:10),itemBuilder:(c,i)=>DishRow(dish:ds[i]));}));}}
class ProfilePage extends ConsumerWidget {
  const ProfilePage({required this.onNavigate});
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final locale = ref.watch(localeProvider);
    final mode = ref.watch(themeModeProvider);
    final isArabic = locale?.languageCode == 'ar';
    final isFrench = locale?.languageCode == 'fr';

    return PageFrame(
      title: tr(context, 'Your space', 'Votre espace', 'المساحة ديالك'),
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: context.blueTint,
                child: Icon(Icons.person, color: context.tileBlue),
              ),
              title: Text(
                session.signedIn && session.name.isNotEmpty
                    ? session.name
                    : tr(context, 'Welcome, neighbor', 'Bienvenue, voisin', 'مرحبا الجار'),
              ),
              subtitle: Text(
                session.signedIn
                    ? session.phone
                    : tr(context, 'Browsing as a guest', 'Navigation en invité', 'كتتصفح كضيف'),
              ),
              trailing: session.signedIn
                  ? null
                  : TextButton(
                      onPressed: () => context.go('/login'),
                      child: Text(tr(context, 'Sign in', 'Connexion', 'دخول')),
                    ),
            ),
          ),
          if (!session.signedIn) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => context.go('/login'),
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: Text(tr(context, 'Create your account', 'Créer votre compte', 'صايب حسابك')),
            ),
          ],
          if (session.signedIn)
            FutureBuilder<IdTokenResult>(
              future: FirebaseAuth.instance.currentUser?.getIdTokenResult(),
              builder: (context, snapshot) {
                if (snapshot.data?.claims?['admin'] != true) return const SizedBox.shrink();
                return SettingTile(
                  icon: Icons.admin_panel_settings_outlined,
                  title: 'Admin panel',
                  subtitle: 'Manage the Koulfdar marketplace',
                  onTap: () => context.push('/admin'),
                );
              },
            ),
          const SizedBox(height: 14),
          GroupLabel(tr(context, 'PREFERENCES', 'PRÉFÉRENCES', 'التفضيلات')),
          SettingTile(
            icon: Icons.language,
            title: tr(context, 'Language', 'Langue', 'اللغة'),
            subtitle: isFrench ? 'Français' : isArabic ? 'العربية' : 'English',
            onTap: () => languageSheet(context, ref),
          ),
          SettingTile(
            icon: Icons.dark_mode_outlined,
            title: tr(context, 'Appearance', 'Apparence', 'المظهر'),
            subtitle: mode.name,
            onTap: () => themeSheet(context, ref),
          ),
          const SizedBox(height: 14),
          GroupLabel(tr(context, 'YOUR KOULFDAR', 'VOTRE KOULFDAR', 'KOULFDAR ديالك')),
          if (!session.signedIn)
            SettingTile(
              icon: Icons.soup_kitchen_outlined,
              title: tr(context, 'Cook with Koulfdar', 'Cuisiner avec Koulfdar', 'الطبخ مع كولفدار'),
              subtitle: tr(context, 'Discover how to share your homemade food', 'Découvrez comment partager votre cuisine maison', 'اكتشف كيفاش تشارك ماكلة الدار ديالك'),
              onTap: () => context.push('/chef/intro'),
            )
          else if (session.cookStatus == CookStatus.none)
            SettingTile(
              icon: Icons.soup_kitchen_outlined,
              title: tr(context, 'Cook with Koulfdar', 'Cuisiner avec Koulfdar', 'الطبخ مع كولفدار'),
              subtitle: tr(context, 'Discover your cook space and get started', 'Découvrez votre espace cuisinier', 'اكتشف فضاء الطباخ وبدا'),
              onTap: () => context.push('/chef/intro'),
            )
          else if (session.cookStatus == CookStatus.pending)
            SettingTile(
              icon: Icons.hourglass_top_rounded,
              title: tr(context, 'Cook application under review', 'Candidature en cours', 'طلب الانضمام قيد المراجعة'),
              subtitle: tr(context, 'Tap to refresh your application status', 'Touchez pour actualiser le statut', 'ضغط باش تحدث حالة الطلب ديالك'),
              onTap: () async {
                await ref.read(sessionProvider.notifier).refreshCookStatus();
                if (!context.mounted) return;
                final refreshed = ref.read(sessionProvider);
                showInfo(
                  context,
                  tr(context, 'Cook application', 'Candidature cuisine', 'طلب الطباخ'),
                  refreshed.cookStatus == CookStatus.approved
                      ? tr(context, 'Your cook profile is approved and published. You can open your studio now.', 'Votre profil cuisinier est approuvé et publié. Vous pouvez ouvrir votre espace.', 'الملف ديال الطباخ تقبل وتنشر. تقدر تحل الاستوديو ديالك.')
                      : tr(context, 'Your application is still waiting for approval and publication. You can keep browsing as a buyer.', 'Votre candidature attend encore sa validation et sa publication. Vous pouvez continuer comme acheteur.', 'الطلب ديالك باقي كيتسنى القبول والنشر. تقدر تبقى تتصفح كمشتري.'),
                );
              },
            )
          else
            SettingTile(
              icon: Icons.storefront_rounded,
              title: tr(context, 'Open my cook studio', 'Ouvrir mon espace cuisine', 'حل فضاء الطباخ'),
              subtitle: tr(context, 'Manage your menu and incoming orders', 'Gérez votre menu et vos commandes', 'سير القائمة والطلبات ديالك'),
              onTap: () async {
                await ref.read(sessionProvider.notifier).switchRole(AppRole.cook);
                if (context.mounted) context.go('/chef/studio');
              },
            ),
          SettingTile(
            icon: Icons.favorite_border,
            title: tr(context, 'Saved dishes', 'Plats favoris', 'الأطباق المفضلة'),
            onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const SavedPage())),
          ),
          SettingTile(
            icon: Icons.help_outline,
            title: tr(context, 'Help & support', 'Aide et assistance', 'المساعدة'),
            subtitle: 'hello@koulfdar.ma',
            onTap: () => showInfo(context, 'Koulfdar', 'hello@koulfdar.ma'),
          ),
          if (session.signedIn)
            OutlinedButton.icon(
              onPressed: () async {
                await ref.read(sessionProvider.notifier).signOut();
                ref.invalidate(ordersProvider);
                ref.invalidate(favoriteDishesProvider);
                ref.invalidate(favoriteCooksProvider);
                ref.invalidate(deliveryAddressProvider);
                if (context.mounted) onNavigate(0);
              },
              icon: const Icon(Icons.logout),
              label: Text(tr(context, 'Sign out', 'Déconnexion', 'خروج')),
            ),
          SettingTile(
            icon: Icons.support_agent_outlined,
            title: tr(context, 'Report a problem', 'Signaler un problème', 'بلغ على مشكل'),
            subtitle: tr(context, 'Send a complaint to the Koulfdar team', 'Envoyer une réclamation à Koulfdar', 'صيفط شكاية لفريق كولفدار'),
            onTap: () => _showComplaintDialog(context),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              'KOULFDAR · ' + AppConfig.appVersion,
              style: TextStyle(color: context.mutedColor, fontSize: 11, letterSpacing: 1.2),
            ),
          ),
        ],
      ),
    );
  }
}
class _StudioHome extends ConsumerWidget {
  const _StudioHome({required this.onBrowse});
  final VoidCallback onBrowse;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(cookOrdersProvider);
    final dishes = ref.watch(studioDishesProvider);
    final paused = ref.watch(cookPausedProvider);
    final total = orders.fold<int>(0, (sum, order) => sum + order.total);
    return CustomScrollView(
      slivers: <Widget>[
        SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverToBoxAdapter(
            child: Row(children: <Widget>[
              Expanded(child: Text(tr(context, 'Your kitchen, your business', 'Votre cuisine, votre activité', 'مطبخك، مشروعك'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900))),
              IconButton.filledTonal(onPressed: onBrowse, icon: const Icon(Icons.storefront)),
            ]),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(
            child: SwitchListTile(
              value: paused,
              title: Text(paused ? tr(context, 'Kitchen paused', 'Cuisine en pause', 'المطبخ موقوف') : tr(context, 'Taking orders today', 'Commandes ouvertes', 'كنستقبل الطلبات')),
              onChanged: (value) => ref.read(cookPausedProvider.notifier).set(value),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(18),
          sliver: SliverGrid.count(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.5,
            children: <Widget>[
              Metric(label: tr(context, 'New requests', 'Nouvelles demandes', 'طلبات جديدة'), value: orders.where((o) => o.status == OrderStatus.requested).length.toString(), icon: Icons.notifications_active),
              Metric(label: tr(context, 'Menu items', 'Plats au menu', 'أطباق القائمة'), value: dishes.length.toString(), icon: Icons.restaurant_menu),
              Metric(label: 'Orders', value: orders.length.toString(), icon: Icons.receipt_long),
              Metric(label: 'Sales (MAD)', value: total.toString(), icon: Icons.payments),
            ],
          ),
        ),
        SliverToBoxAdapter(child: SectionTitle(title: tr(context, 'Latest requests', 'Dernières demandes', 'آخر الطلبات'), action: '', onTap: () {})),
        SliverPadding(
          padding: const EdgeInsets.all(18),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => Padding(padding: const EdgeInsets.only(bottom: 10), child: OrderTile(order: orders[index], cookMode: true)),
              childCount: orders.length.clamp(0, 4).toInt(),
            ),
          ),
        ),
      ],
    );
  }
}
class StudioOrdersPage extends ConsumerWidget {
  const StudioOrdersPage();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(cookOrdersProvider);
    final empty = EmptyView(
      title: tr(context, 'No requests yet', 'Pas encore de demandes', 'مازال ما كايناش طلبات'),
      subtitle: tr(context, 'New orders will appear here.', 'Les commandes apparaîtront ici.', 'الطلبات غادي يبانوا هنا.'),
      icon: Icons.inbox,
    );
    return PageFrame(
      title: tr(context, 'Incoming orders', 'Commandes reçues', 'الطلبات الواردة'),
      child: orders.isEmpty
          ? empty
          : ListView.separated(
              padding: const EdgeInsets.all(18),
              itemCount: orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) => OrderTile(order: orders[index], cookMode: true),
            ),
    );
  }
}

class StudioDishesPage extends ConsumerWidget {
  const StudioDishesPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dishes = ref.watch(studioDishesProvider);
    final approved = dishes.where((dish) =>
        dish.moderationStatus == 'available' ||
        dish.moderationStatus == 'paused').toList()
      ..sort((a, b) => a.title.en.toLowerCase().compareTo(b.title.en.toLowerCase()));
    final availableCount = approved.where((dish) => dish.isActive).length;
    final hiddenCount = approved.length - availableCount;
    final pendingCount = dishes.where((dish) =>
        dish.moderationStatus == 'pending' ||
        dish.moderationStatus == 'draft').length;

    return PageFrame(
      title: tr(context, 'My menu', 'Mon menu', 'قائمتي'),
      fab: FloatingActionButton.extended(
        onPressed: () => dishEditor(context, ref),
        icon: const Icon(Icons.add),
        label: Text(tr(context, 'Add meal', 'Ajouter un plat', 'أضف وجبة')),
      ),
      child: dishes.isEmpty
          ? EmptyView(
              title: tr(context, 'Your menu is waiting', 'Votre menu vous attend', 'القائمة ديالك كتسناك'),
              subtitle: tr(
                context,
                'Add each meal once. It will stay saved here, so later you only need to switch availability on or off.',
                'Ajoutez chaque plat une seule fois. Il restera ici : vous pourrez ensuite activer ou désactiver sa disponibilité.',
                'زيد كل وجبة غير مرة وحدة. غادي تبقى محفوظة هنا، ومن بعد غير فعل أو وقف التوفر ديالها.',
              ),
              icon: Icons.menu_book_outlined,
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: context.softFill,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: context.borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr(context, 'Your saved meals', 'Vos plats enregistrés', 'الوجبات المحفوظة'),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        tr(
                          context,
                          'Keep your menu ready. Turn a meal on when you can prepare it, and turn it off when it is not available.',
                          'Gardez votre menu prêt. Activez un plat quand vous pouvez le préparer et désactivez-le lorsqu’il n’est plus disponible.',
                          'خلي القائمة واجدة. فعل الوجبة ملي تقدر توجدها، ووقفها ملي ما تبقاش متوفرة.',
                        ),
                        style: TextStyle(color: context.mutedColor, fontSize: 12),
                      ),
                      const SizedBox(height: 13),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Chip(
                            avatar: const Icon(Icons.check_circle_outline, size: 17),
                            label: Text('$availableCount ${tr(context, 'available', 'disponibles', 'متوفرة')}'),
                          ),
                          Chip(
                            avatar: const Icon(Icons.pause_circle_outline, size: 17),
                            label: Text('$hiddenCount ${tr(context, 'turned off', 'désactivés', 'متوقفة')}'),
                          ),
                          if (pendingCount > 0)
                            Chip(
                              avatar: const Icon(Icons.hourglass_top, size: 17),
                              label: Text('$pendingCount ${tr(context, 'in review', 'en validation', 'قيد المراجعة')}'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ...dishes.map((dish) {
                  final waiting = dish.moderationStatus == 'pending' ||
                      dish.moderationStatus == 'draft';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: AppImage(url: dish.cover, width: 76, height: 76),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    dish.title.of(Localizations.localeOf(context)),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.w900),
                                  ),
                                  const SizedBox(height: 4),
                                  Text('${dish.price} MAD', style: TextStyle(color: context.inkPrimary, fontWeight: FontWeight.w800)),
                                  const SizedBox(height: 5),
                                  Text(
                                    waiting
                                        ? tr(context, 'Waiting for admin approval', 'En attente de validation', 'في انتظار موافقة الإدارة')
                                        : dish.isActive
                                            ? tr(context, 'Visible to customers', 'Visible aux clients', 'ظاهرة للزبائن')
                                            : tr(context, 'Hidden from customers', 'Masqué aux clients', 'مخفية عن الزبائن'),
                                    style: TextStyle(fontSize: 11, color: waiting ? context.mutedColor : dish.isActive ? context.successColor : context.mutedColor),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (waiting)
                              const Chip(label: Text('Review'))
                            else
                              Switch.adaptive(
                                value: dish.isActive,
                                onChanged: (value) async {
                                  try {
                                    await ref.read(studioDishesProvider.notifier).setActive(dish.id, value);
                                  } catch (error) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text(error.toString())),
                                      );
                                    }
                                  }
                                },
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
    );
  }
}

class EarningsPage extends ConsumerWidget {
  const EarningsPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final completed = ref.watch(cookOrdersProvider)
        .where((order) => order.status == OrderStatus.completed)
        .toList();
    final total = completed.fold<int>(0, (sum, order) => sum + order.chefNet);
    final commission = completed.fold<int>(0, (sum, order) => sum + order.commissionAmount);
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    final monday = todayOnly.subtract(Duration(days: todayOnly.weekday - 1));
    final daily = List<int>.filled(7, 0);
    for (final order in completed) {
      final date = DateTime(order.createdAt.year, order.createdAt.month, order.createdAt.day);
      final index = date.difference(monday).inDays;
      if (index >= 0 && index < 7) daily[index] += order.chefNet;
    }
    final maxDaily = daily.fold<int>(0, (a, b) => a > b ? a : b);

    return PageFrame(
      title: tr(context, 'Earnings', 'Revenus', 'الأرباح'),
      child: completed.isEmpty
          ? EmptyView(
              title: tr(context, 'Your first sale is ahead', 'Votre première vente arrive', 'أول بيعة ديالك قريبة'),
              subtitle: tr(context, 'Completed orders and real sales will appear here.', 'Les commandes terminées et les ventes réelles apparaîtront ici.', 'الطلبات المكتملة والمبيعات الحقيقية غادي يبانوا هنا.'),
              icon: Icons.payments_outlined,
            )
          : ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(color: context.tileBlue, borderRadius: BorderRadius.circular(22)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tr(context, 'Your net earnings after commission', 'Vos revenus nets après commission', 'مداخيلك الصافية بعد العمولة'), style: const TextStyle(color: Colors.white70)),
                      Text('$total MAD', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900)),
                      Text('${completed.length} orders · ${commission} MAD platform commission', style: const TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(tr(context, 'This week', 'Cette semaine', 'هاد السيمانة'), style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                SizedBox(
                  height: 160,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List<Widget>.generate(7, (index) => Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              height: maxDaily == 0 ? 2 : (daily[index] / maxDaily * 112).clamp(2, 112).toDouble(),
                              decoration: BoxDecoration(
                                color: daily[index] == maxDaily && maxDaily > 0 ? context.tileBlue : context.saffron,
                                borderRadius: BorderRadius.circular(7),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(['M', 'T', 'W', 'T', 'F', 'S', 'S'][index], style: TextStyle(color: context.mutedColor)),
                          ],
                        ),
                      ),
                    )),
                  ),
                ),
              ],
            ),
    );
  }
}
class DishCard extends ConsumerWidget{const DishCard({required this.dish,required this.cook,required this.onTap,this.compact=false});final Dish dish;final Cook? cook;final VoidCallback onTap;final bool compact;@override Widget build(BuildContext context,WidgetRef ref){final saved=ref.watch(favoriteDishesProvider).contains(dish.id);final locale=Localizations.localeOf(context);return InkWell(onTap:onTap,borderRadius:BorderRadius.circular(18),child:Container(width:compact?null:218,clipBehavior:Clip.antiAlias,decoration:BoxDecoration(color:context.cardColor,borderRadius:BorderRadius.circular(18),border:Border.all(color:context.borderColor),boxShadow:[BoxShadow(color:Colors.black.withValues(alpha:.04),blurRadius:12,offset:const Offset(0,4))]),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Expanded(flex:6,child:Stack(fit:StackFit.expand,children:[AppImage(url:dish.cover),Positioned(top:8,right:8,child:Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:5),decoration:BoxDecoration(color:context.cardColor.withValues(alpha:.95),borderRadius:BorderRadius.circular(20)),child:Text('★ '+dish.ratingAvg.toStringAsFixed(1),style:const TextStyle(fontSize:11,fontWeight:FontWeight.w800)))),Positioned(top:4,left:4,child:IconButton.filledTonal(onPressed:()=>ref.read(favoriteDishesProvider.notifier).toggle(dish.id),icon:Icon(saved?Icons.favorite:Icons.favorite_border,color:saved?Colors.red:null),style:IconButton.styleFrom(backgroundColor:context.cardColor.withValues(alpha:.9))))])),Expanded(flex:4,child:Padding(padding:const EdgeInsets.all(10),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(dish.title.of(locale),maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:13,fontWeight:FontWeight.w800)),Text(cook?.name.of(locale)??'Home cook',maxLines:1,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:11,color:context.mutedColor)),const Spacer(),Row(children:[Text(dish.price.toString()+' MAD',style:TextStyle(color:context.inkPrimary,fontWeight:FontWeight.w900)),const Spacer(),Text(dish.prepMinutes.toString()+'m',style:TextStyle(color:context.mutedColor,fontSize:11))])])))])));}}
class DishRow extends StatelessWidget{const DishRow({required this.dish});final Dish dish;@override Widget build(BuildContext context)=>InkWell(onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>DishPage(dish:dish))),child:Container(padding:const EdgeInsets.all(9),decoration:BoxDecoration(color:context.cardColor,borderRadius:BorderRadius.circular(16),border:Border.all(color:context.borderColor)),child:Row(children:[ClipRRect(borderRadius:BorderRadius.circular(12),child:AppImage(url:dish.cover,width:78,height:78)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(dish.title.of(Localizations.localeOf(context)),maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.w800)),Text(dish.price.toString()+' MAD',style:TextStyle(color:context.inkPrimary,fontWeight:FontWeight.w900)),Text(cat(context,dish.category),style:TextStyle(color:context.mutedColor,fontSize:11))])),const Icon(Icons.chevron_right)])));}
class CookMini extends StatelessWidget{const CookMini({required this.cook});final Cook cook;@override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:context.cardColor,borderRadius:BorderRadius.circular(16),border:Border.all(color:context.borderColor)),child:Row(children:[CircleAvatar(backgroundImage:NetworkImage(cook.avatarUrl)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(cook.name.of(Localizations.localeOf(context)),style:const TextStyle(fontWeight:FontWeight.w800)),Text(cook.neighborhood.of(Localizations.localeOf(context)),style:TextStyle(color:context.mutedColor,fontSize:12))])),if(cook.verified)Icon(Icons.verified,color:context.successColor)]));}
class OrderTile extends ConsumerWidget{
 const OrderTile({required this.order,this.cookMode=false});final Order order;final bool cookMode;
 @override Widget build(BuildContext context,WidgetRef ref){
  return InkWell(borderRadius:BorderRadius.circular(17),onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>OrderDetailPage(orderId:order.id))),child:Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:context.cardColor,borderRadius:BorderRadius.circular(17),border:Border.all(color:context.borderColor)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Row(children:[Expanded(child:Text('Order #'+order.code,style:const TextStyle(fontWeight:FontWeight.w900))),Text(order.status.name,style:TextStyle(color:context.tileBlue,fontWeight:FontWeight.w800))]),
   const SizedBox(height:8),Text(order.items.map((i)=>i.qty.toString()+' × '+i.title.of(Localizations.localeOf(context))).join(' · '),maxLines:2,overflow:TextOverflow.ellipsis),
   const SizedBox(height:8),Row(children:[Text(order.total.toString()+' MAD',style:TextStyle(color:context.inkPrimary,fontWeight:FontWeight.w900)),const Spacer(),Text(order.fulfillment==Fulfillment.delivery?'Delivery':'Pickup',style:TextStyle(color:context.mutedColor,fontSize:12)),const SizedBox(width:5),Icon(Icons.chevron_right,color:context.mutedColor,size:18)]),
   if(cookMode&&order.status.isActive)...[const SizedBox(height:10),Row(children:[if(order.status==OrderStatus.requested)Expanded(child:OutlinedButton(onPressed:()=>ref.read(ordersProvider.notifier).decline(order.id),child:Text(tr(context,'Decline','Refuser','رفض')))),if(order.status==OrderStatus.requested)const SizedBox(width:8),Expanded(child:ElevatedButton(onPressed:()=>ref.read(ordersProvider.notifier).advance(order.id),child:Text(nextStatus(context,order.status))))]) ]
   else if(!cookMode&&order.status==OrderStatus.requested)Align(alignment:AlignmentDirectional.centerEnd,child:TextButton(onPressed:()=>ref.read(ordersProvider.notifier).cancelByBuyer(order.id),child:Text(tr(context,'Cancel request','Annuler','إلغاء الطلب'))))
   else if(!cookMode&&order.status==OrderStatus.completed&&order.rating==null)Align(alignment:AlignmentDirectional.centerEnd,child:TextButton(onPressed:()=>rateDialog(context,ref,order.id),child:Text(tr(context,'Rate this cook','Évaluer','قيم الطباخة')))),
   if([OrderStatus.accepted,OrderStatus.declined,OrderStatus.preparing,OrderStatus.ready,OrderStatus.completed].contains(order.status))
     Align(alignment:AlignmentDirectional.centerEnd,child:TextButton.icon(
       onPressed:()=>context.push('/chat/${order.id}'),
       icon:const Icon(Icons.chat_bubble_outline_rounded,size:18),
       label:Text(tr(context,'Open chat','Ouvrir le chat','فتح المحادثة')),
     ))
  ])));
 }
}
class OrderDetailPage extends ConsumerWidget{
 const OrderDetailPage({required this.orderId});final String orderId;
 @override Widget build(BuildContext context,WidgetRef ref){
  final order=ref.watch(orderByIdProvider(orderId));
  if(order==null)return Scaffold(appBar:AppBar(),body:EmptyView(title:tr(context,'Order not found','Commande introuvable','الطلب ما لقايناهش'),subtitle:'',icon:Icons.receipt_long));
  return Scaffold(appBar:AppBar(title:Text(tr(context,'Order details','Détails de la commande','تفاصيل الطلب'))),body:ListView(padding:const EdgeInsets.all(20),children:[
   Text('K-'+order.code,style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w900)),
   const SizedBox(height:6),Text(order.status.name.toUpperCase(),style:TextStyle(color:context.tileBlue,fontWeight:FontWeight.w900,letterSpacing:1)),
   const SizedBox(height:20),Text(tr(context,'Your items','Vos articles','الأطباق ديالك'),style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900)),
   const SizedBox(height:10),...order.items.map((item)=>ListTile(contentPadding:EdgeInsets.zero,title:Text(item.title.of(Localizations.localeOf(context))),subtitle:Text('Qty: '+item.qty.toString()),trailing:Text(item.lineTotal.toString()+' MAD',style:const TextStyle(fontWeight:FontWeight.w800)))),
   const Divider(height:28),InfoLine(icon:Icons.payments_outlined,label:tr(context,'Payment method','Mode de paiement','طريقة الدفع'),value:tr(context,'Cash on delivery','Paiement à la livraison','الدفع عند الاستلام')),
   if(order.fulfillment==Fulfillment.delivery&&order.addressNote.isNotEmpty)InfoLine(icon:Icons.location_on_outlined,label:tr(context,'Delivery address','Adresse de livraison','عنوان التوصيل'),value:order.addressNote),
   const Divider(height:28),InfoLine(icon:Icons.payments_outlined,label:tr(context,'Total','Total','المجموع'),value:order.total.toString()+' MAD'),
   InfoLine(icon:Icons.delivery_dining_outlined,label:tr(context,'Fulfilment','Mode de retrait','طريقة الاستلام'),value:order.fulfillment==Fulfillment.delivery?tr(context,'Delivery','Livraison','توصيل'):tr(context,'Pickup','À emporter','استلام')),
   const SizedBox(height:22),Text(tr(context,'Order progress','Suivi de commande','تتبع الطلب'),style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900)),
   const SizedBox(height:12),...order.history.map((event)=>Padding(padding:const EdgeInsets.only(bottom:14),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(Icons.check_circle_rounded,color:context.successColor),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(event.status.name,style:const TextStyle(fontWeight:FontWeight.w800)),Text(event.at.toLocal().toString().substring(0,16),style:TextStyle(color:context.mutedColor,fontSize:12))]))]))),
   if(order.status==OrderStatus.completed&&order.rating==null)SizedBox(width:double.infinity,child:ElevatedButton(onPressed:()=>rateDialog(context,ref,order.id),child:Text(tr(context,'Rate this cook','Évaluer la cuisinière','قيم الطباخة')))),
  ]));
 }
}
String nextStatus(BuildContext c,OrderStatus s){switch(s){case OrderStatus.requested:return tr(c,'Accept order','Accepter','قبول الطلب');case OrderStatus.accepted:return tr(c,'Start preparing','Commencer','بدا التحضير');case OrderStatus.preparing:return tr(c,'Mark ready','Marquer prête','علم أنه واجد');case OrderStatus.ready:return tr(c,'Complete','Terminer','كمل');default:return tr(c,'Update','Mettre à jour','تحديث');}}
class PageFrame extends StatelessWidget{const PageFrame({required this.title,required this.child,this.fab});final String title;final Widget child;final Widget? fab;@override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(title,style:const TextStyle(fontWeight:FontWeight.w900))),body:child,floatingActionButton:fab);}
class SectionTitle extends StatelessWidget{const SectionTitle({required this.title,required this.action,required this.onTap});final String title,action;final VoidCallback onTap;@override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.fromLTRB(20,23,20,11),child:Row(children:[Expanded(child:Text(title,style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900))),if(action.isNotEmpty)TextButton(onPressed:onTap,child:Text(action))]));}
class InfoLine extends StatelessWidget{const InfoLine({required this.icon,required this.label,required this.value});final IconData icon;final String label,value;@override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.symmetric(vertical:8),child:Row(children:[Icon(icon,color:context.tileBlue),const SizedBox(width:12),Expanded(child:Text(label)),Text(value,style:const TextStyle(fontWeight:FontWeight.w800))]));}
class QuantityStepper extends StatelessWidget{const QuantityStepper({required this.value,required this.onChanged});final int value;final ValueChanged<int> onChanged;@override Widget build(BuildContext context)=>Container(decoration:BoxDecoration(color:context.softFill,borderRadius:BorderRadius.circular(14)),child:Row(mainAxisSize:MainAxisSize.min,children:[IconButton(onPressed:value>1?()=>onChanged(value-1):null,icon:const Icon(Icons.remove),visualDensity:VisualDensity.compact),Text(value.toString(),style:const TextStyle(fontWeight:FontWeight.w900)),IconButton(onPressed:value<20?()=>onChanged(value+1):null,icon:const Icon(Icons.add),visualDensity:VisualDensity.compact)]));}
class Stat extends StatelessWidget{const Stat({required this.value,required this.label});final String value,label;@override Widget build(BuildContext context)=>Expanded(child:Column(children:[Text(value,style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900)),Text(label,style:TextStyle(color:context.mutedColor,fontSize:11))]));}
class Metric extends StatelessWidget{const Metric({required this.label,required this.value,required this.icon});final String label,value;final IconData icon;@override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:context.cardColor,borderRadius:BorderRadius.circular(17),border:Border.all(color:context.borderColor)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Icon(icon,color:context.tileBlue),Text(value,style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.w900)),Text(label,style:TextStyle(color:context.mutedColor,fontSize:11))]));}
class SettingTile extends StatelessWidget{const SettingTile({required this.icon,required this.title,required this.onTap,this.subtitle});final IconData icon;final String title;final String? subtitle;final VoidCallback onTap;@override Widget build(BuildContext context)=>ListTile(contentPadding:EdgeInsets.zero,leading:Container(width:42,height:42,decoration:BoxDecoration(color:context.softFill,borderRadius:BorderRadius.circular(13)),child:Icon(icon,color:context.tileBlue)),title:Text(title,style:const TextStyle(fontWeight:FontWeight.w700)),subtitle:subtitle==null?null:Text(subtitle!,style:TextStyle(color:context.mutedColor,fontSize:12)),trailing:const Icon(Icons.chevron_right),onTap:onTap);}
class GroupLabel extends StatelessWidget{const GroupLabel(this.label);final String label;@override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.only(bottom:7,top:4),child:Text(label,style:TextStyle(color:context.mutedColor,fontWeight:FontWeight.w900,fontSize:11,letterSpacing:1)));}
class EmptyView extends StatelessWidget{const EmptyView({required this.title,required this.subtitle,required this.icon});final String title,subtitle;final IconData icon;@override Widget build(BuildContext context)=>Center(child:Padding(padding:const EdgeInsets.all(30),child:Column(mainAxisSize:MainAxisSize.min,children:[Container(width:90,height:90,decoration:BoxDecoration(color:context.softFill,shape:BoxShape.circle),child:Icon(icon,size:38,color:context.tileBlue)),const SizedBox(height:18),Text(title,textAlign:TextAlign.center,style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900)),const SizedBox(height:8),Text(subtitle,textAlign:TextAlign.center,style:TextStyle(color:context.mutedColor,height:1.5))])));}
class LoadingView extends StatelessWidget{const LoadingView();@override Widget build(BuildContext context)=>Center(child:Column(mainAxisSize:MainAxisSize.min,children:[const CircularProgressIndicator(),const SizedBox(height:14),Text(tr(context,'Preparing your table…','On prépare votre table…','كنوجدو ليك الطابلة…'))]));}
class RetryView extends StatelessWidget{const RetryView({required this.onRetry});final VoidCallback onRetry;@override Widget build(BuildContext context)=>Center(child:Column(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.cloud_off_rounded,size:44),Text(tr(context,'Could not load the menu','Impossible de charger le menu','ما قدرناش نحملو القائمة')),ElevatedButton(onPressed:onRetry,child:Text(tr(context,'Try again','Réessayer','عاود حاول')))]));}
void signIn(BuildContext context,WidgetRef ref) => context.go('/login');
void languageSheet(BuildContext context,WidgetRef ref)=>showModalBottomSheet<void>(context:context,showDragHandle:true,builder:(s)=>Column(mainAxisSize:MainAxisSize.min,children:[for(final l in const [('العربية','ar'),('English','en'),('Français','fr')])ListTile(title:Text(l.$1),onTap:(){ref.read(localeProvider.notifier).setLocale(Locale(l.$2));Navigator.pop(s);})]));
void themeSheet(BuildContext context,WidgetRef ref)=>showModalBottomSheet<void>(context:context,showDragHandle:true,builder:(s)=>Column(mainAxisSize:MainAxisSize.min,children:[for(final m in ThemeMode.values)ListTile(title:Text(m.name),onTap:(){ref.read(themeModeProvider.notifier).setThemeMode(m);Navigator.pop(s);})]));
void showInfo(BuildContext context,String title,String body)=>showDialog<void>(context:context,builder:(d)=>AlertDialog(title:Text(title),content:Text(body),actions:[TextButton(onPressed:()=>Navigator.pop(d),child:const Text('OK'))]));
void rateDialog(BuildContext context,WidgetRef ref,String id){int stars=5;final comment=TextEditingController();showDialog<void>(context:context,builder:(d)=>StatefulBuilder(builder:(c,set)=>AlertDialog(title:Text(tr(c,'How was the food?','Comment était le repas ?','كيف جاتك الماكلة؟')),content:Column(mainAxisSize:MainAxisSize.min,children:[Row(mainAxisAlignment:MainAxisAlignment.center,children:List.generate(5,(i)=>IconButton(onPressed:()=>set(()=>stars=i+1),icon:Icon(i<stars?Icons.star:Icons.star_border,color:const Color(0xFFF2A900))))),TextField(controller:comment,maxLines:3,maxLength:500,decoration:InputDecoration(hintText:tr(c,'Share a short review (optional)','Laissez un avis (facultatif)','شارك رأيك (اختياري)')))]),actions:[ElevatedButton(onPressed:(){ref.read(ordersProvider.notifier).rate(id,stars,comment:comment.text);Navigator.pop(d);},child:Text(tr(c,'Send review','Envoyer l’avis','صيفط التقييم')))]))).then((_)=>comment.dispose());}
void showFilters(BuildContext context,WidgetRef ref){final old=ref.read(searchFiltersProvider);int price=old.maxPrice;double rating=old.minRating;bool today=old.availableToday;showModalBottomSheet<void>(context:context,isScrollControlled:true,showDragHandle:true,builder:(s)=>StatefulBuilder(builder:(c,set)=>Padding(padding:const EdgeInsets.all(22),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[Text(tr(c,'Refine your search','Affiner la recherche','صفي البحث'),style:Theme.of(c).textTheme.titleLarge),Text(tr(c,'Maximum price','Prix maximum','أقصى ثمن')+' · '+price.toString()+' MAD'),Slider(value:price.toDouble(),min:20,max:120,divisions:20,onChanged:(v)=>set(()=>price=v.round())),Text(tr(c,'Minimum rating','Note minimale','أقل تقييم')),Slider(value:rating,min:0,max:5,divisions:5,onChanged:(v)=>set(()=>rating=v)),SwitchListTile(value:today,title:Text(tr(c,'Available today','Disponible aujourd’hui','متوفر اليوم')),onChanged:(v)=>set(()=>today=v)),Row(children:[Expanded(child:OutlinedButton(onPressed:(){ref.read(searchFiltersProvider.notifier).reset();Navigator.pop(s);},child:Text(tr(c,'Reset','Réinitialiser','إعادة')))),const SizedBox(width:10),Expanded(child:ElevatedButton(onPressed:(){ref.read(searchFiltersProvider.notifier).set(old.copyWith(maxPrice:price,minRating:rating,availableToday:today));Navigator.pop(s);},child:Text(tr(c,'Apply','Appliquer','طبق'))))])]))));}
void dishEditor(BuildContext context, WidgetRef ref, {Dish? existing}) {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) { context.go('/login'); return; }
  final title = TextEditingController(text: existing?.title.en ?? '');
  final description = TextEditingController(text: existing?.description.en ?? '');
  final price = TextEditingController(text: existing?.price.toString() ?? '');
  const ingredientOptions = <String, Map<String, String>>{
    'Chicken': {'ar':'دجاج','fr':'Poulet'},
    'Beef': {'ar':'لحم البقر','fr':'Bœuf'},
    'Lamb': {'ar':'لحم الغنم','fr':'Agneau'},
    'Fish': {'ar':'سمك','fr':'Poisson'},
    'Shrimp': {'ar':'قمرون','fr':'Crevettes'},
    'Potatoes': {'ar':'بطاطس','fr':'Pommes de terre'},
    'Carrots': {'ar':'جزر','fr':'Carottes'},
    'Tomatoes': {'ar':'طماطم','fr':'Tomates'},
    'Onions': {'ar':'بصل','fr':'Oignons'},
    'Garlic': {'ar':'ثوم','fr':'Ail'},
    'Olive oil': {'ar':'زيت الزيتون','fr':'Huile d’olive'},
    'Olives': {'ar':'زيتون','fr':'Olives'},
    'Preserved lemon': {'ar':'حامض مصير','fr':'Citron confit'},
    'Coriander': {'ar':'قزبر','fr':'Coriandre'},
    'Parsley': {'ar':'معدنوس','fr':'Persil'},
    'Couscous': {'ar':'كسكس','fr':'Couscous'},
    'Chickpeas': {'ar':'حمص','fr':'Pois chiches'},
    'Lentils': {'ar':'عدس','fr':'Lentilles'},
    'Almonds': {'ar':'لوز','fr':'Amandes'},
    'Peanuts': {'ar':'كاوكاو','fr':'Cacahuètes'},
    'Eggs': {'ar':'بيض','fr':'Œufs'},
    'Milk': {'ar':'حليب','fr':'Lait'},
    'Butter': {'ar':'زبدة','fr':'Beurre'},
    'Wheat flour': {'ar':'دقيق القمح','fr':'Farine de blé'},
    'Semolina': {'ar':'سميدة','fr':'Semoule'},
    'Zucchini': {'ar':'قرعة خضرا','fr':'Courgette'},
    'Pumpkin': {'ar':'قرع أحمر','fr':'Potiron'},
    'Raisins': {'ar':'زبيب','fr':'Raisins secs'},
    'Honey': {'ar':'عسل','fr':'Miel'},
    'Sesame': {'ar':'زنجلان','fr':'Sésame'},
    'Mint': {'ar':'نعناع','fr':'Menthe'},
    'Ginger': {'ar':'سكنجبير','fr':'Gingembre'},
    'Cumin': {'ar':'كمون','fr':'Cumin'},
    'Paprika': {'ar':'تحميرة','fr':'Paprika'},
    'Turmeric': {'ar':'خرقوم','fr':'Curcuma'},
    'Cinnamon': {'ar':'قرفة','fr':'Cannelle'},
    'Saffron': {'ar':'زعفران','fr':'Safran'},
    'Black pepper': {'ar':'إبزار','fr':'Poivre noir'},
    'Salt': {'ar':'ملح','fr':'Sel'},
    'Sugar': {'ar':'سكر','fr':'Sucre'},
    'Yeast': {'ar':'خميرة','fr':'Levure'},
    'Dates': {'ar':'تمر','fr':'Dattes'},
    'Orange blossom water': {'ar':'ماء الزهر','fr':'Eau de fleur d’oranger'},
    'Cabbage': {'ar':'ملفوف','fr':'Chou'},
    'Green peas': {'ar':'جلبانة','fr':'Petits pois'},
    'Green beans': {'ar':'لوبيا خضرا','fr':'Haricots verts'},
    'Bell pepper': {'ar':'فلفلة','fr':'Poivron'},
    'Eggplant': {'ar':'دنجال','fr':'Aubergine'},
    'Rice': {'ar':'روز','fr':'Riz'},
    'Vermicelli': {'ar':'شعرية','fr':'Vermicelles'},
  };
  final selectedIngredients = <String>{};
  final previousIngredients = (existing?.ingredients.en ?? '')
      .split(',').map((e) => e.trim()).where((e) => e.isNotEmpty);
  for (final previous in previousIngredients) {
    for (final option in ingredientOptions.entries) {
      if (option.key == previous || option.value['ar'] == previous || option.value['fr'] == previous) {
        selectedIngredients.add(option.key);
      }
    }
  }
  final selectedTags = <DietaryTag>{...?existing?.tags};
  var category = existing?.category ?? DishCategory.tajine;
  var portions = existing?.portions ?? 2;
  var quantity = existing?.quantityLeft ?? 10;
  var prepMinutes = existing?.prepMinutes ?? 45;
  var availableToday = existing?.availableToday ?? true;
  var availabilityMode=existing?.mode??AvailabilityMode.daily;
  final selectedDays=<int>{...?existing?.days};
  final portionPrices=<String,TextEditingController>{for(final size in ['small','medium','large']) size:TextEditingController(text:existing?.portionPrices[size]?.toString()??'')};
  final extraName=TextEditingController();final extraPrice=TextEditingController();
  final comboName=TextEditingController();final comboPrice=TextEditingController();
  final extras=<Map<String,dynamic>>[...?existing?.extras];final combos=<Map<String,dynamic>>[...?existing?.combos];
  var ramadan=existing?.isRamadanSpecial??false;var breakfast=existing?.isBreakfast??false;var family=existing?.familyFriendly??false;

  showModalBottomSheet<void>(
    context: context, isScrollControlled: true, useSafeArea: true, showDragHandle: true,
    builder: (sheet) => StatefulBuilder(builder: (context, setSheet) => Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .88,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(existing == null
              ? tr(context,'Create a menu item','Créer un plat','أضف طبقاً جديداً')
              : tr(context,'Edit your dish','Modifier votre plat','تعديل الطبق'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          Text(tr(context,'Give customers the details they need to order with confidence.',
            'Donnez aux clients les détails nécessaires pour commander.',
            'عطي للزبائن التفاصيل باش يطلبو بثقة.'),
            style: TextStyle(color: context.mutedColor)),
          const SizedBox(height: 14),
          Expanded(child: ListView(children: [
            Container(height: 108, decoration: BoxDecoration(color: context.softFill,
              borderRadius: BorderRadius.circular(18), border: Border.all(color: context.borderColor)),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.add_a_photo_outlined,size:29,color:context.mutedColor),
                const SizedBox(height:5),
                Text(tr(context,'Dish photo','Photo du plat','صورة الطبق'),style:const TextStyle(fontWeight:FontWeight.w800)),
                Text(tr(context,'Photo upload unlocks after Firebase Storage is activated.',
                  'L’ajout de photos sera disponible après activation de Storage.',
                  'إضافة الصور ستكون متاحة بعد تفعيل Storage.'),
                  textAlign:TextAlign.center,style:TextStyle(fontSize:11,color:context.mutedColor)),
              ])),
            const SizedBox(height:13),
            TextField(controller:title,textCapitalization:TextCapitalization.sentences,
              decoration:InputDecoration(labelText:tr(context,'Dish name','Nom du plat','اسم الطبق'),
                hintText:'e.g. Chicken tajine with olives',prefixIcon:const Icon(Icons.restaurant_menu))),
            const SizedBox(height:11),
            DropdownButtonFormField<DishCategory>(value:category,
              decoration:InputDecoration(labelText:tr(context,'Category','Catégorie','الصنف')),
              items:DishCategory.values.map((v)=>DropdownMenuItem(value:v,child:Text(cat(context,v)))).toList(),
              onChanged:(v){if(v!=null)setSheet(()=>category=v);}),
            const SizedBox(height:11),
            TextField(controller:description,minLines:2,maxLines:4,
              decoration:InputDecoration(labelText:tr(context,'Description','Description','وصف الطبق'),
                hintText:tr(context,'What makes this dish special?','Qu’est-ce qui rend ce plat spécial ?','شنو المميز فهاد الطبق؟'),
                alignLabelWithHint:true)),
            const SizedBox(height:17),
            Text(tr(context,'Ingredients','Ingrédients','المكونات'),
              style:Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight:FontWeight.w900)),
            Text(tr(context,'Select every ingredient used in the recipe.','Sélectionnez les ingrédients utilisés.','اختار المكونات المستعملة فالوصفة.'),
              style:TextStyle(fontSize:12,color:context.mutedColor)),
            const SizedBox(height:8),
            Wrap(spacing:7,runSpacing:2,children:ingredientOptions.entries.map((entry)=>FilterChip(
              label:Text(entry.value['ar']!),
              selected:selectedIngredients.contains(entry.key),
              onSelected:(v)=>setSheet((){if(v){selectedIngredients.add(entry.key);}else{selectedIngredients.remove(entry.key);}}),
            )).toList()),
            const SizedBox(height:17),
            Text(tr(context,'Dietary information','Informations alimentaires','معلومات غذائية'),
              style:Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight:FontWeight.w900)),
            const SizedBox(height:7),
            Wrap(spacing:7,children:DietaryTag.values.map((tag)=>FilterChip(
              label:Text(switch(tag){
                DietaryTag.vegetarian=>tr(context,'Vegetarian','Végétarien','نباتي'),
                DietaryTag.vegan=>tr(context,'Vegan','Végétalien','نباتي صرف'),
                DietaryTag.nuts=>tr(context,'Contains nuts','Contient des noix','يحتوي على المكسرات'),
                DietaryTag.gluten=>'Gluten',
                DietaryTag.dairy=>tr(context,'Dairy','Produits laitiers','الحليب ومشتقاته'),
                DietaryTag.eggs=>tr(context,'Eggs','Œufs','البيض'),
                DietaryTag.spicy=>tr(context,'Spicy','Épicé','حار'),
              }),
              selected:selectedTags.contains(tag),
              onSelected:(v)=>setSheet((){if(v){selectedTags.add(tag);}else{selectedTags.remove(tag);}}),
            )).toList()),
            const SizedBox(height:17),
            TextField(controller:price,keyboardType:TextInputType.number,
              decoration:const InputDecoration(labelText:'Price per portion (MAD)',prefixIcon:Icon(Icons.payments_outlined))),
            const SizedBox(height:10),
            Text(tr(context,'Optional portion sizes','Tailles de portions','أحجام الحصص الاختيارية'),style:Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight:FontWeight.w900)),
            for(final size in ['small','medium','large']) Padding(padding:const EdgeInsets.only(top:7),child:TextField(controller:portionPrices[size],keyboardType:TextInputType.number,decoration:InputDecoration(labelText:switch(size){'small'=>tr(context,'Small · MAD','Petit · MAD','صغير · درهم'),'medium'=>tr(context,'Medium · MAD','Moyen · MAD','متوسط · درهم'),_=>tr(context,'Large / family · MAD','Grand / familial · MAD','كبير / عائلي · درهم')}))),
            const SizedBox(height:14),
            Text(tr(context,'Extras and add-ons','Suppléments','إضافات'),style:Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight:FontWeight.w900)),
            Row(children:[Expanded(child:TextField(controller:extraName,decoration:InputDecoration(labelText:tr(context,'Extra name','Nom du supplément','اسم الإضافة')))),const SizedBox(width:8),SizedBox(width:95,child:TextField(controller:extraPrice,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'MAD'))),IconButton(onPressed:(){final v=int.tryParse(extraPrice.text);if(extraName.text.trim().isNotEmpty&&v!=null&&v>=0)setSheet((){extras.add({'name':extraName.text.trim(),'price':v});extraName.clear();extraPrice.clear();});},icon:const Icon(Icons.add_circle))]),
            ...extras.map((e)=>ListTile(dense:true,title:Text(e['name'].toString()),trailing:Text('+ ${e['price']} MAD'))),
            const SizedBox(height:12),
            Text(tr(context,'Meal combos','Menus combinés','وجبات مركبة'),style:Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight:FontWeight.w900)),
            Row(children:[Expanded(child:TextField(controller:comboName,decoration:InputDecoration(labelText:tr(context,'Combo name','Nom du menu','اسم الوجبة المركبة')))),const SizedBox(width:8),SizedBox(width:95,child:TextField(controller:comboPrice,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'MAD'))),IconButton(onPressed:(){final v=int.tryParse(comboPrice.text);if(comboName.text.trim().isNotEmpty&&v!=null&&v>0)setSheet((){combos.add({'name':comboName.text.trim(),'price':v});comboName.clear();comboPrice.clear();});},icon:const Icon(Icons.add_circle))]),
            ...combos.map((e)=>ListTile(dense:true,title:Text(e['name'].toString()),trailing:Text('${e['price']} MAD'))),
            const SizedBox(height:12),
            SwitchListTile(contentPadding:EdgeInsets.zero,value:ramadan,title:Text(tr(context,'Ramadan special','Spécial Ramadan','عرض رمضان')),onChanged:(v)=>setSheet(()=>ramadan=v)),
            SwitchListTile(contentPadding:EdgeInsets.zero,value:breakfast,title:Text(tr(context,'Breakfast menu','Menu petit-déjeuner','قائمة الفطور')),onChanged:(v)=>setSheet(()=>breakfast=v)),
            SwitchListTile(contentPadding:EdgeInsets.zero,value:family,title:Text(tr(context,'Family portions available','Portions familiales','حصص عائلية')),onChanged:(v)=>setSheet(()=>family=v)),
            const SizedBox(height:11),
            Row(children:[
              Expanded(child:DropdownButtonFormField<int>(value:portions,
                decoration:InputDecoration(labelText:tr(context,'Portions / order','Portions','الحصص')),
                items:[1,2,3,4,5,6,8,10].map((v)=>DropdownMenuItem(value:v,child:Text('$v'))).toList(),
                onChanged:(v){if(v!=null)setSheet(()=>portions=v);})),
              const SizedBox(width:10),
              Expanded(child:DropdownButtonFormField<int>(value:quantity,
                decoration:InputDecoration(labelText:tr(context,'Stock today','Stock du jour','الكمية اليوم')),
                items:[0,1,2,3,5,10,15,20,30,50].map((v)=>DropdownMenuItem(value:v,child:Text('$v'))).toList(),
                onChanged:(v){if(v!=null)setSheet(()=>quantity=v);})),
            ]),
            const SizedBox(height:11),
            DropdownButtonFormField<int>(value:prepMinutes,
              decoration:InputDecoration(labelText:tr(context,'Preparation time','Temps de préparation','وقت التحضير')),
              items:[15,20,30,45,60,90,120].map((v)=>DropdownMenuItem(value:v,child:Text('$v min'))).toList(),
              onChanged:(v){if(v!=null)setSheet(()=>prepMinutes=v);}),
            const SizedBox(height:12),
            DropdownButtonFormField<AvailabilityMode>(value:availabilityMode,decoration:InputDecoration(labelText:tr(context,'Menu schedule','Planning du menu','جدولة القائمة')),items:AvailabilityMode.values.map((v)=>DropdownMenuItem(value:v,child:Text(switch(v){AvailabilityMode.daily=>tr(context,'Every day','Chaque jour','كل نهار'),AvailabilityMode.weekly=>tr(context,'Selected weekdays','Jours sélectionnés','أيام محددة'),AvailabilityMode.preorder=>tr(context,'Pre-order only','Sur précommande','طلب مسبق فقط')}))).toList(),onChanged:(v){if(v!=null)setSheet(()=>availabilityMode=v);}),
            if(availabilityMode==AvailabilityMode.weekly)...[
              const SizedBox(height:8),Text(tr(context,'Choose serving days','Choisissez les jours','اختار أيام التقديم')),
              Wrap(spacing:6,children:[1,2,3,4,5,6,7].map((day){const labels=['','Mon','Tue','Wed','Thu','Fri','Sat','Sun'];const ar=['','الإثنين','الثلاثاء','الأربعاء','الخميس','الجمعة','السبت','الأحد'];final selected=selectedDays.contains(day);return FilterChip(label:Text(tr(context,labels[day],labels[day],ar[day])),selected:selected,onSelected:(v)=>setSheet((){if(v){selectedDays.add(day);}else{selectedDays.remove(day);}}));}).toList()),
            ],
            SwitchListTile(contentPadding:EdgeInsets.zero,value:availableToday,
              title:Text(tr(context,'Available today','Disponible aujourd’hui','متوفر اليوم')),
              subtitle:Text(tr(context,'Customers can order this dish today.','Les clients peuvent commander aujourd’hui.','يمكن للزبائن طلب هذا الطبق اليوم.')),
              onChanged:(v)=>setSheet(()=>availableToday=v)),
          ])),
          const SizedBox(height:10),
          SizedBox(width:double.infinity,child:FilledButton.icon(
            onPressed:() async {
              final amount=int.tryParse(price.text.trim());
              if(availabilityMode==AvailabilityMode.weekly&&selectedDays.isEmpty){ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(tr(context,'Choose at least one serving day.','Choisissez au moins un jour.','اختار نهار واحد على الأقل.'))));return;}
              if(title.text.trim().isEmpty||amount==null||amount<=0||selectedIngredients.isEmpty){
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(
                  tr(context,'Add a name, valid price and at least one ingredient.',
                    'Ajoutez un nom, un prix valide et au moins un ingrédient.',
                    'دخل الاسم والثمن واختار مكون واحد على الأقل.'))));
                return;
              }
              final dish=Dish(
                id:existing?.id??ref.read(studioDishesProvider.notifier).newId(),cookId:user.uid,
                title:LocalizedText.same(title.text.trim()),
                description:LocalizedText.same(description.text.trim()),
                ingredients:LocalizedText(
                  selectedIngredients.map((key)=>key).join(', '),
                  selectedIngredients.map((key)=>ingredientOptions[key]!['fr']!).join(', '),
                  selectedIngredients.map((key)=>ingredientOptions[key]!['ar']!).join('، '),
                ),
                photos:existing?.photos??const <String>[],price:amount,portions:portions,
                category:category,tags:selectedTags,availableToday:availableToday,
                quantityLeft:quantity,prepMinutes:prepMinutes,
                ratingAvg:existing?.ratingAvg??0,ratingCount:existing?.ratingCount??0,
                isActive:existing?.isActive??false,isNew:existing==null,
                moderationStatus:existing?.moderationStatus??'pending',
                mode:availabilityMode,
                days:availabilityMode==AvailabilityMode.weekly?selectedDays:const <int>{1,2,3,4,5,6,7},
                portionPrices:{for(final entry in portionPrices.entries) if(int.tryParse(entry.value.text.trim())!=null && int.parse(entry.value.text.trim())>0) entry.key:int.parse(entry.value.text.trim())},
                extras:extras,combos:combos,isRamadanSpecial:ramadan,isBreakfast:breakfast,familyFriendly:family,
              );
              try{
                await ref.read(studioDishesProvider.notifier).upsert(dish);
                if(sheet.mounted)Navigator.pop(sheet);
              }catch(error){
                if(!context.mounted)return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content:Text(error.toString().replaceFirst('Bad state: ',''))));
              }
            },
            icon:const Icon(Icons.check_circle_outline),
            label:Text(tr(context,'Submit dish for review','Envoyer pour validation','إرسال الطبق للمراجعة')),
          )),
        ]),
      ),
    )),
  );
}


void showAddressPicker(BuildContext context, WidgetRef ref) {
  final label = TextEditingController();
  final details = TextEditingController();
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheet) => StatefulBuilder(
      builder: (context, setSheet) {
        final state = ref.read(deliveryAddressProvider);
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, MediaQuery.viewInsetsOf(context).bottom + 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr(context, 'Your delivery location', 'Votre adresse de livraison', 'عنوان التوصيل ديالك'),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                Text(
                  state.latitude == null
                      ? tr(context, 'Set a location to filter cooks by real distance.', 'Définissez une position pour filtrer les cuisiniers par distance.', 'حدد الموقع باش نقلبو على الطباخين حسب المسافة.')
                      : tr(context, 'Choose how far from your location you want to discover.', 'Choisissez jusqu’où chercher autour de vous.', 'اختار شحال نبعدو عليك فالبحث.'),
                  style: TextStyle(color: Theme.of(context).hintColor),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      try {
                        await ref.read(deliveryAddressProvider.notifier).useCurrentLocation();
                        setSheet(() {});
                      } catch (error) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(error.toString().replaceFirst('Bad state: ', ''))),
                        );
                      }
                    },
                    icon: const Icon(Icons.my_location_rounded),
                    label: Text(tr(context, 'Use my current location', 'Utiliser ma position actuelle', 'استعمل الموقع ديالي دابا')),
                  ),
                ),
                ...state.addresses.where((a) => a.id != 'unset').map((address) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(address.isCurrentLocation ? Icons.my_location : Icons.home_outlined),
                  title: Text(address.label, style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(address.details),
                  trailing: state.selected.id == address.id
                      ? const Icon(Icons.check_circle, color: AppColors.mintGreen)
                      : null,
                  onTap: () async {
                    await ref.read(deliveryAddressProvider.notifier).select(address.id);
                    if (context.mounted) Navigator.pop(sheet);
                  },
                )),
                const Divider(),
                Text(tr(context, 'Search radius', 'Rayon de recherche', 'نطاق البحث'),
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                Slider(
                  value: state.radiusKm,
                  min: 1,
                  max: 50,
                  divisions: 49,
                  label: '${state.radiusKm.round()} km',
                  onChanged: (value) async {
                    await ref.read(deliveryAddressProvider.notifier).setRadius(value);
                    setSheet(() {});
                  },
                ),
                Text('${state.radiusKm.round()} km',
                    style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                TextField(
                  controller: label,
                  decoration: InputDecoration(labelText: tr(context, 'Address name (Home, Work...)', 'Nom (Maison, Travail...)', 'اسم العنوان (الدار، الخدمة...)')),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: details,
                  minLines: 1,
                  maxLines: 2,
                  decoration: InputDecoration(labelText: tr(context, 'Street, building, floor, instructions', 'Rue, immeuble, étage, instructions', 'الزنقة، العمارة، الطابق، تعليمات التوصيل')),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      if (label.text.trim().isEmpty || details.text.trim().isEmpty) return;
                      await ref.read(deliveryAddressProvider.notifier).add(
                        label: label.text.trim(),
                        details: details.text.trim(),
                      );
                      if (context.mounted) Navigator.pop(sheet);
                    },
                    icon: const Icon(Icons.add_location_alt_outlined),
                    label: Text(tr(context, 'Save address', 'Enregistrer l’adresse', 'حفظ العنوان')),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

Future<void> _showComplaintDialog(BuildContext context) async {
  final subject=TextEditingController();final description=TextEditingController();
  try{
    await showDialog<void>(context:context,builder:(dialogContext)=>AlertDialog(
      title:Text(tr(dialogContext,'Report a problem','Signaler un problème','بلغ على مشكل')),
      content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
        TextField(controller:subject,decoration:InputDecoration(labelText:tr(dialogContext,'Subject','Sujet','الموضوع'))),
        TextField(controller:description,minLines:3,maxLines:6,maxLength:2000,decoration:InputDecoration(labelText:tr(dialogContext,'Describe the issue','Décrivez le problème','شرح المشكل'))),
      ])),
      actions:[
        TextButton(onPressed:()=>Navigator.pop(dialogContext),child:Text(tr(dialogContext,'Cancel','Annuler','إلغاء'))),
        FilledButton(onPressed:() async {
          final uid=FirebaseAuth.instance.currentUser?.uid;
          if(uid==null||subject.text.trim().isEmpty||description.text.trim().length<10){ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(tr(context,'Sign in and describe the issue in at least 10 characters.','Connectez-vous et décrivez le problème en 10 caractères minimum.','دخل لحسابك وشرح المشكل فـ10 حروف على الأقل.'))));return;}
          try{await FirebaseFirestore.instance.collection('complaints').add({'buyerId':uid,'subject':subject.text.trim(),'description':description.text.trim(),'status':'open','createdAt':FieldValue.serverTimestamp()});if(dialogContext.mounted)Navigator.pop(dialogContext);if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(tr(context,'Your report was sent.','Votre signalement a été envoyé.','تصيفطات الشكاية ديالك.'))));}
          catch(e){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}
        },child:Text(tr(dialogContext,'Send','Envoyer','صيفط'))),
      ],
    ));
  }finally{subject.dispose();description.dispose();}
}

Future<void> _applyPromotion(BuildContext context,WidgetRef ref) async {
  final controller=TextEditingController();
  try{
    final accepted=await showDialog<bool>(context:context,builder:(dialog)=>AlertDialog(title:Text(tr(dialog,'Promotion code','Code promo','كود التخفيض')),content:TextField(controller:controller,textCapitalization:TextCapitalization.characters,decoration:InputDecoration(hintText:'KOULFDAR10')),actions:[TextButton(onPressed:()=>Navigator.pop(dialog,false),child:Text(tr(dialog,'Cancel','Annuler','إلغاء'))),FilledButton(onPressed:()=>Navigator.pop(dialog,true),child:Text(tr(dialog,'Apply','Appliquer','طبق')))]));
    if(accepted!=true)return;
    final code=controller.text.trim().toUpperCase();
    final result=await FirebaseFirestore.instance.collection('promotions').where('code',isEqualTo:code).where('isActive',isEqualTo:true).limit(1).get();
    if(result.docs.isEmpty){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(tr(context,'Promotion code not found or inactive.','Code promo introuvable ou inactif.','كود التخفيض غير صالح أو غير نشط.'))));return;}
    final percent=(result.docs.first.data()['discountPercent'] as num?)?.toDouble()??0;
    ref.read(cartProvider.notifier).setPromotion(code,percent);
    if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(tr(context,'Promotion applied.','Promotion appliquée.','تم تطبيق التخفيض.'))));
  }catch(e){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}
  finally{controller.dispose();}
}
