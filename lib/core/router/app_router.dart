import 'package:beauty_app/features/auth/presentation/screens/login_screen.dart';
import 'package:beauty_app/features/auth/presentation/screens/register_screen.dart';
import 'package:beauty_app/features/auth/presentation/screens/splash_screen.dart';
import 'package:beauty_app/features/discoveries/presentation/screens/business_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_providers.dart';


class AppRoutes {
  AppRoutes._();

  // Auth
  static const String splash     = '/';
  static const String onboarding = '/onboarding';
  static const String login      = '/auth/login';
  static const String register   = '/auth/register';
  static const String verifyOtp  = '/auth/verify-otp';
  static const String resetPwd   = '/auth/reset-password';

  // Customer shell
  static const String home          = '/home';
  static const String search        = '/search';
  static const String businessDetail = '/business/:businessId';
  static const String serviceDetail  = '/service/:serviceId';
  static const String productDetail  = '/product/:productId';
  static const String categories     = '/categories';

  // Appointments
  static const String availability    = '/book/:serviceId/availability';
  static const String confirmBooking  = '/book/:serviceId/confirm';
  static const String myAppointments  = '/appointments';
  static const String appointmentDetail = '/appointments/:appointmentId';

  // Orders / Commerce
  static const String cart      = '/cart';
  static const String checkout  = '/checkout';
  static const String orders    = '/orders';
  static const String orderDetail = '/orders/:orderId';

  // Chat
  static const String inbox        = '/inbox';
  static const String conversation = '/inbox/:conversationId';

  // Profile
  static const String profile       = '/profile';
  static const String editProfile   = '/profile/edit';
  static const String subscription  = '/subscription';

  // Business dashboard (provider role)
  static const String dashboard         = '/dashboard';
  static const String dashboardServices = '/dashboard/services';
  static const String dashboardProducts = '/dashboard/products';
  static const String dashboardSchedule = '/dashboard/schedule';
  static const String dashboardOrders   = '/dashboard/orders';
  static const String dashboardInventory = '/dashboard/inventory';
  static const String dashboardAnalytics = '/dashboard/analytics';
}


final appRouterProvider = Provider<GoRouter>((ref) {
  final isAuthenticated = ref.watch(isAuthenticatedProvider);
  final isProvider      = ref.watch(isProviderUserProvider);
  final authState    = ref.watch(authNotifierProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final isOnAuth = state.matchedLocation.startsWith('/auth');
      final isOnSplash = state.matchedLocation == AppRoutes.splash;

      //still loading session , stay on splash
      if(authState is AuthInitial || authState is AuthLoading ) {
        return isOnSplash ? null : AppRoutes.splash;
      }

      if(!isAuthenticated){
        if(isOnAuth) return null;

        return AppRoutes.login;
      }

      if(isAuthenticated){
        if(isOnAuth || isOnSplash){
          return isProvider ? AppRoutes.dashboard : AppRoutes.home;
        }
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, _) => const SplashScreen(),
      ),


      GoRoute(
        path: AppRoutes.login,
        builder: (_, _) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (_,_) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.verifyOtp,
        builder: (_, state) {
          final phone = state.uri.queryParameters['phone'] ?? '';
          return _PlaceholderScreen('Verify OTP — $phone');
        },
      ),
      GoRoute(
        path: AppRoutes.resetPwd,
        builder: (_, _) => const _PlaceholderScreen('Reset Password'),
      ),

      ShellRoute(
        builder: (context, state, child) => _CustomerShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (_, _) => const _PlaceholderScreen('Home'),
          ),
          GoRoute(
            path: AppRoutes.search,
            builder: (_, _) => const _PlaceholderScreen('Search'),
          ),
          GoRoute(
            path: AppRoutes.myAppointments,
            builder: (_, _) => const _PlaceholderScreen('My Appointments'),
          ),
          GoRoute(
            path: AppRoutes.inbox,
            builder: (_, _) => const _PlaceholderScreen('Inbox'),
          ),
          GoRoute(
            path: AppRoutes.profile,
            builder: (_, _) => const _PlaceholderScreen('Profile'),
          ),
        ],
      ),

      GoRoute(
        path: '/business/:businessId',
        builder: (_, state) => BusinessDetailScreen(businessId: state.pathParameters['businessId']!)
      ),
      GoRoute(
        path: '/book/:serviceId/availability',
        builder: (_, state) => _PlaceholderScreen(
          'Availability for service ${state.pathParameters['serviceId']}',
        ),
      ),
      GoRoute(
        path: '/book/:serviceId/confirm',
        builder: (_, state) => _PlaceholderScreen(
          'Confirm booking for ${state.pathParameters['serviceId']}',
        ),
      ),
      GoRoute(
        path: '/appointments/:appointmentId',
        builder: (_, state) => _PlaceholderScreen(
          'Appointment ${state.pathParameters['appointmentId']}',
        ),
      ),

      GoRoute(path: AppRoutes.cart,     builder: (_, _) => const _PlaceholderScreen('Cart')),
      GoRoute(path: AppRoutes.checkout, builder: (_, _) => const _PlaceholderScreen('Checkout')),
      GoRoute(path: AppRoutes.orders,   builder: (_, _) => const _PlaceholderScreen('Orders')),
      GoRoute(
        path: '/orders/:orderId',
        builder: (_, state) => _PlaceholderScreen(
          'Order ${state.pathParameters['orderId']}',
        ),
      ),

      GoRoute(
        path: '/inbox/:conversationId',
        builder: (_, state) => _PlaceholderScreen(
          'Conversation ${state.pathParameters['conversationId']}',
        ),
      ),

      ShellRoute(
        builder: (context, state, child) => _DashboardShell(child: child),
        routes: [
          GoRoute(path: AppRoutes.dashboard,          builder: (_, _) => const _PlaceholderScreen('Dashboard Home')),
          GoRoute(path: AppRoutes.dashboardServices,  builder: (_, _) => const _PlaceholderScreen('My Services')),
          GoRoute(path: AppRoutes.dashboardProducts,  builder: (_, _) => const _PlaceholderScreen('My Products')),
          GoRoute(path: AppRoutes.dashboardSchedule,  builder: (_, _) => const _PlaceholderScreen('Schedule')),
          GoRoute(path: AppRoutes.dashboardOrders,    builder: (_, _) => const _PlaceholderScreen('Business Orders')),
          GoRoute(path: AppRoutes.dashboardInventory, builder: (_, _) => const _PlaceholderScreen('Inventory')),
          GoRoute(path: AppRoutes.dashboardAnalytics, builder: (_, _) => const _PlaceholderScreen('Analytics')),
        ],
      ),
    ],
  );
});




class _CustomerShell extends StatelessWidget {
  const _CustomerShell({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined),         selectedIcon: Icon(Icons.home),         label: 'Home'),
          NavigationDestination(icon: Icon(Icons.search_outlined),       selectedIcon: Icon(Icons.search),       label: 'Discover'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined),selectedIcon: Icon(Icons.calendar_month),label: 'Bookings'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline),   selectedIcon: Icon(Icons.chat_bubble),  label: 'Chat'),
          NavigationDestination(icon: Icon(Icons.person_outline),        selectedIcon: Icon(Icons.person),       label: 'Profile'),
        ],
        onDestinationSelected: (index) {
          final routes = [
            AppRoutes.home, AppRoutes.search,
            AppRoutes.myAppointments, AppRoutes.inbox, AppRoutes.profile,
          ];
          context.go(routes[index]);
        },
        selectedIndex: _selectedIndex(context),
      ),
    );
  }

  int _selectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/search'))       return 1;
    if (location.startsWith('/appointments')) return 2;
    if (location.startsWith('/inbox'))        return 3;
    if (location.startsWith('/profile'))      return 4;
    return 0;
  }
}

class _DashboardShell extends StatelessWidget {
  const _DashboardShell({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Overview'),
          NavigationDestination(icon: Icon(Icons.spa_outlined),       selectedIcon: Icon(Icons.spa),       label: 'Services'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: 'Schedule'),
          NavigationDestination(icon: Icon(Icons.shopping_bag_outlined), selectedIcon: Icon(Icons.shopping_bag), label: 'Orders'),
          NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart), label: 'Analytics'),
        ],
        onDestinationSelected: (index) {
          final routes = [
            AppRoutes.dashboard, AppRoutes.dashboardServices,
            AppRoutes.dashboardSchedule, AppRoutes.dashboardOrders,
            AppRoutes.dashboardAnalytics,
          ];
          context.go(routes[index]);
        },
        selectedIndex: _selectedIndex(context),
      ),
    );
  }

  int _selectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/dashboard/services'))  return 1;
    if (location.startsWith('/dashboard/schedule'))  return 2;
    if (location.startsWith('/dashboard/orders'))    return 3;
    if (location.startsWith('/dashboard/analytics')) return 4;
    return 0;
  }
}

class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen(this.name);
  final String name;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: Center(
        child: Text(name, style: Theme.of(context).textTheme.headlineMedium),
      ),
    );
  }
}