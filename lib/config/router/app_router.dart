import 'package:flutter_riverpod/flutter_riverpod.dart' show Provider;
import 'package:go_router/go_router.dart';
import '../../features/auth/auth.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/products/products.dart';
import 'app_router_notifier.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  final appRouterNotifier = ref.read(appRouterNotifierProvider);

  return GoRouter(
      initialLocation: '/splash',
      refreshListenable: appRouterNotifier,
      routes: [
        // * Primera pantalla
        GoRoute(
          path: '/splash',
          builder: (context, state) => const CheckAuthStatusScreen(),
        ),

        // * Auth Routes
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/register',
          builder: (context, state) => const RegisterScreen(),
        ),

        ///* Product Routes
        GoRoute(
          path: '/',
          builder: (context, state) => const ProductsScreen(),
        ),
        GoRoute(
          path: '/product/:id',
          builder: (context, state) => ProductScreen(
              productId: state.pathParameters['id'] ?? 'no-product-id'),
        ),
      ],
      redirect: (context, state) {
        final isGoingTo = state.matchedLocation;
        final authStatus = appRouterNotifier.authStatus;

        // print('authStatus: $authStatus');
        // print('isGoingTo: $isGoingTo');

        if (isGoingTo == '/splash' && authStatus == AuthStatus.checking) {
          return null;
        }

        if (authStatus == AuthStatus.notAuthenticated) {
          if (isGoingTo == '/login' || isGoingTo == '/register') {
            return null;
          }

          return '/login';
        }

        if (authStatus == AuthStatus.authenticated) {
          if (isGoingTo == '/login' ||
              isGoingTo == '/register' ||
              isGoingTo == '/splash') {
            return '/';
          }

          // if user is admin... etc.
        }

        return null;
      });
});
