import 'package:go_router/go_router.dart';
import '../../features/marketplace/presentation/marketplace_screens.dart';
import 'route_names.dart';

final GoRouter appRouter=GoRouter(initialLocation:'/',routes:<RouteBase>[
 GoRoute(path:'/',name:RouteNames.home,builder:(context,state)=>const HomeScreen()),
 GoRoute(path:'/search',builder:(context,state)=>SearchScreen(initialCategory:state.uri.queryParameters['category'])),
 GoRoute(path:'/dish/:id',builder:(context,state)=>DishDetailScreen(id:state.pathParameters['id']??'tagine')),
 GoRoute(path:'/favorites',name:RouteNames.favorites,builder:(context,state)=>const FavoritesScreen()),
 GoRoute(path:'/orders',name:RouteNames.orders,builder:(context,state)=>const OrdersScreen()),
 GoRoute(path:'/profile',name:RouteNames.profile,builder:(context,state)=>const ProfileScreen()),
 GoRoute(path:'/cart',builder:(context,state)=>const CartScreen()),
 GoRoute(path:'/checkout',builder:(context,state)=>const CheckoutScreen()),
 GoRoute(path:'/cook',builder:(context,state)=>const CookDashboardScreen()),
]);
