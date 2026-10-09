import 'package:beauty_app/features/dashboard/presentation/screens/business_profile_screen.dart';
import 'package:beauty_app/features/dashboard/presentation/screens/business_profile_screen_setup.dart';
import 'package:beauty_app/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:beauty_app/core/errors/failures.dart';
import '../constants/app_constants.dart';
import '../../shared/providers/core_providers.dart';
import 'package:ionicons_plus/ionicons_plus.dart';

import '../../features/appointments/domain/entities/service_booking_args.dart';
import '../../features/appointments/presentation/screens/appointment_detail_screen.dart';
import '../../features/appointments/presentation/screens/availability_screen.dart';
import '../../features/appointments/presentation/screens/confirm_booking_screen.dart';
import '../../features/appointments/presentation/screens/my_appointment_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/verify_otp_screen.dart';
import '../../features/chat/presentation/screens/conversation_screen.dart';
import '../../features/chat/presentation/screens/inbox_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_analytics_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_inventory_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_orders_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_products_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_schedule_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_services_screen.dart';
import '../../features/discoveries/domain/entities/service.dart';
import '../../features/discoveries/presentation/screens/business_detail_screen.dart';
import '../../features/discoveries/presentation/screens/category_screen.dart';
import '../../features/discoveries/presentation/screens/home_screen.dart';
import '../../features/discoveries/presentation/screens/product_detail_screen.dart';
import '../../features/discoveries/presentation/screens/search_screen.dart';
import '../../features/discoveries/presentation/screens/service_detail_screen.dart';
import '../../features/orders/presentation/screens/cart_screen.dart';
import '../../features/orders/presentation/screens/checkout_screen.dart';
import '../../features/orders/presentation/screens/order_detail_screen.dart';
import '../../features/orders/presentation/screens/orders_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/subscription/presentation/screens/subscription_screen.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/dashboard/presentation/screens/dashboard_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AppRoutes {
  AppRoutes._();

  // Auth
  static const String onboarding = '/onboarding';
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String verifyOtp = '/auth/verify-otp';
  static const String resetPwd = '/auth/reset-password';
  static const String forgotPassword = '/auth/forgot-password';

  // Customer shell
  static const String home = '/home';
  static const String search = '/search';
  static const String businessDetail = '/business/:businessId';
  static const String serviceDetail = '/service/:serviceId';
  static const String productDetail = '/product/:productId';
  static const String categories = '/categories';

  // Appointments
  static const String availability = '/book/:serviceId/availability';
  static const String confirmBooking = '/book/:serviceId/confirm';
  static const String myAppointments = '/appointments';
  static const String appointmentDetail = '/appointments/:appointmentId';

  // Orders / Commerce
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String orders = '/orders';
  static const String orderDetail = '/orders/:orderId';

  // Chat
  static const String inbox = '/inbox';
  static const String conversation = '/inbox/:conversationId';

  // Profile
  static const String profile = '/profile';
  static const String editProfile = '/profile/edit';
  static const String subscription = '/subscription';

  // Business dashboard (provider role)
  static const String dashboard = '/dashboard';
  static const String dashboardServices = '/dashboard/services';
  static const String dashboardProducts = '/dashboard/products';
  static const String dashboardSchedule = '/dashboard/schedule';
  static const String dashboardOrders = '/dashboard/orders';
  static const String dashboardInventory = '/dashboard/inventory';
  static const String dashboardAnalytics = '/dashboard/analytics';
  static const dashboardProfile = '/dashboard/profile';

  static void goToAvailability(
    BuildContext context, {
    required String serviceId,
    required String businessId,
    required String serviceName,
    required String businessName,
    double? servicePrice,
    int? durationMinutes,
  }) {
    context.push(
      '/book/$serviceId/availability',
      extra: ServiceBookingArgs(
        businessId: businessId,
        serviceName: serviceName,
        businessName: businessName,
        servicePrice: servicePrice,
        durationMinutes: durationMinutes,
      ),
    );
  }

  static void goToConversation(
    BuildContext context, {
    required String conversationId,
    required String businessName,
  }) {
    context.push(
      '/inbox/$conversationId',
      extra: ConversationRouteArgs(businessName: businessName),
    );
  }

  static void goToServiceDetail(BuildContext context, Service service) {
    context.push('/service/${service.id}', extra: service);
  }
}

class ConversationRouteArgs {
  const ConversationRouteArgs({required this.businessName});
  final String businessName;
}

/// Screens a guest may NOT open. Everything else (home, search, business /
/// service / product detail, categories) is public.
bool _requiresAuth(String loc) =>
    loc.startsWith('/appointments') ||
    loc.startsWith('/book') ||
    loc.startsWith('/inbox') ||
    loc.startsWith('/profile') ||
    loc.startsWith('/cart') ||
    loc.startsWith('/checkout') ||
    loc.startsWith('/orders') ||
    loc.startsWith('/subscription') ||
    loc.startsWith('/dashboard');

final appRouterProvider = Provider<GoRouter>((ref) {
  final prefs = ref.read(sharedPrefsProvider);
  final seenOnboarding = prefs.getBool(AppConstants.prefIsOnboarded) ?? false;

  final router = GoRouter(
    // First launch: onboarding once. After that: straight to the listings.
    initialLocation: seenOnboarding ? AppRoutes.home : AppRoutes.onboarding,
    debugLogDiagnostics: false,
    refreshListenable: _AuthNotifierListenable(ref),
    redirect: (context, state) {
      final auth = ref.read(authNotifierProvider);
      final loc = state.matchedLocation;

      // Session still being restored (native splash is still showing).
      if (auth is AuthInitial) return null;

      final onAuthOrOnboarding =
          loc.startsWith('/auth') || loc == AppRoutes.onboarding;

      //  Signed in 
      if (auth is AuthAuthenticated) {
        final isProvider = auth.user.isProvider;

        if (onAuthOrOnboarding) {
	//If business then go to their dashboards
	if(isProvider) return AppRoutes.dashboard;
          // Send them back to where they were before being asked to sign in.
          final from = state.uri.queryParameters['from'];
          final safe =
              from != null && from.startsWith('/') && !from.startsWith('//');
          if (safe) return from;
          return isProvider ? AppRoutes.dashboard : AppRoutes.home;
        }
        // Providers live in the dashboard.
        if (isProvider && loc == AppRoutes.home) return AppRoutes.dashboard;
        return null;
      }

      //  Guest (AuthUnauthenticated / AuthError / AuthLoading) 
      if (_requiresAuth(loc)) {
        final from = Uri.encodeComponent(state.uri.toString());
        return '${AppRoutes.login}?from=$from';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (_, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const OnboardingScreen(),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      ),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: AppRoutes.register,
        builder: (_, _) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.verifyOtp,
        builder: (_, state) {
          final phone = state.uri.queryParameters['phone'] ?? '';
          return VerifyOtpScreen(phone: phone);
        },
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, _) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.resetPwd,
        builder: (_, state) => ResetPasswordScreen(
          token: state.uri.queryParameters['token'],
          email: state.uri.queryParameters['email'],
        ),
      ),

      ShellRoute(
        builder: (context, state, child) => _CustomerShell(child: child),
        routes: [
          GoRoute(path: AppRoutes.home, builder: (_, _) => const HomeScreen()),
          GoRoute(
            path: AppRoutes.search,
            builder: (_, _) => const SearchScreen(),
          ),
          GoRoute(
            path: AppRoutes.myAppointments,
            builder: (_, _) => const MyAppointmentsScreen(),
          ),
          GoRoute(
            path: AppRoutes.inbox,
            builder: (_, _) => const InboxScreen(),
          ),
          GoRoute(
            path: AppRoutes.profile,
            builder: (_, _) => const ProfileScreen(),
          ),
        ],
      ),

      GoRoute(
        path: AppRoutes.businessDetail,
        builder: (_, state) => BusinessDetailScreen(
          businessId: state.pathParameters['businessId']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.serviceDetail,
        builder: (_, state) {
          return ServiceDetailScreen(
            serviceId: state.pathParameters['serviceId']!,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.productDetail,
        builder: (_, state) =>
            ProductDetailScreen(productId: state.pathParameters['productId']!),
      ),
      GoRoute(
        path: AppRoutes.categories,
        builder: (_, _) => const CategoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.availability,
        builder: (_, state) {
          final args = state.extra as ServiceBookingArgs?;
          return AvailabilityScreen(
            serviceId: state.pathParameters['serviceId']!,
            businessId: args?.businessId ?? '',
            serviceName: args?.serviceName ?? '',
            businessName: args?.businessName ?? '',
            servicePrice: args?.servicePrice,
            durationMinutes: args?.durationMinutes,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.confirmBooking,
        builder: (_, state) => ConfirmBookingScreen(),
      ),
      GoRoute(
        path: AppRoutes.appointmentDetail,
        builder: (_, state) => AppointmentDetailScreen(
          appointmentId: state.pathParameters['appointmentId']!,
        ),
      ),

      GoRoute(path: AppRoutes.cart, builder: (_, _) => const CartScreen()),
      GoRoute(
        path: AppRoutes.checkout,
        builder: (_, _) => const CheckoutScreen(),
      ),
      GoRoute(path: AppRoutes.orders, builder: (_, _) => const OrdersScreen()),
      GoRoute(
        path: AppRoutes.orderDetail,
        builder: (_, state) =>
            OrderDetailScreen(orderId: state.pathParameters['orderId']!),
      ),

      GoRoute(
        path: AppRoutes.conversation,
        builder: (_, state) {
          final args = state.extra as ConversationRouteArgs?;
          return ConversationScreen(
            conversationId: state.pathParameters['conversationId']!,
            businessName: args?.businessName ?? '',
          );
        },
      ),

      GoRoute(
        path: AppRoutes.editProfile,
        builder: (_, _) => const EditProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.subscription,
        builder: (_, _) => const SubscriptionScreen(),
      ),

      ShellRoute(
        builder: (context, state, child) => _DashboardShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            builder: (_, _) => const DashboardHomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.dashboardServices,
            builder: (_, _) => const DashboardServicesScreen(),
          ),
          GoRoute(
            path: AppRoutes.dashboardProducts,
            builder: (_, _) => const DashboardProductsScreen(),
          ),
          GoRoute(
            path: AppRoutes.dashboardSchedule,
            builder: (_, _) => const DashboardScheduleScreen(),
          ),
          GoRoute(
            path: AppRoutes.dashboardOrders,
            builder: (_, _) => const DashboardOrdersScreen(),
          ),
          GoRoute(
            path: AppRoutes.dashboardInventory,
            builder: (_, _) => const DashboardInventoryScreen(),
          ),
          GoRoute(
            path: AppRoutes.dashboardProfile,
            builder: (_, _) => const BusinessProfileScreen(),
          ),
          GoRoute(
            path: AppRoutes.dashboardAnalytics,
            builder: (_, _) => const DashboardAnalyticsScreen(),
          ),
        ],
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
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
          NavigationDestination(
            icon: Icon(Ionicons.home_outline),
            selectedIcon: Icon(Ionicons.home_outline),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Ionicons.search_outline),
            selectedIcon: Icon(Ionicons.search_outline),
            label: 'Discover',
          ),
          NavigationDestination(
            icon: Icon(Ionicons.calendar_outline),
            selectedIcon: Icon(Ionicons.calendar_outline),
            label: 'Bookings',
          ),
          NavigationDestination(
            icon: Icon(Ionicons.chatbox_ellipses_outline),
            selectedIcon: Icon(Ionicons.chatbox_ellipses_outline),
            label: 'Chat',
          ),
          NavigationDestination(
            icon: Icon(Ionicons.person_circle_outline),
            selectedIcon: Icon(Ionicons.person_circle),
            label: 'Profile',
          ),
        ],
        onDestinationSelected: (index) {
          final routes = [
            AppRoutes.home,
            AppRoutes.search,
            AppRoutes.myAppointments,
            AppRoutes.inbox,
            AppRoutes.profile,
          ];
          context.go(routes[index]);
        },
        selectedIndex: _selectedIndex(context),
      ),
    );
  }

  int _selectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/search')) return 1;
    if (location.startsWith('/appointments')) return 2;
    if (location.startsWith('/inbox')) return 3;
    if (location.startsWith('/profile')) return 4;
    return 0;
  }
}

class _DashboardShell extends ConsumerWidget {
  const _DashboardShell({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(myBusinessProfileProvider);
    final needsSetup = profile.hasError && profile.error is NotFoundFailure;
    if (needsSetup) {
      return const BusinessProfileSetupScreen();
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index(context),
        onDestinationSelected: (i) => context.go(
          [
            AppRoutes.dashboard,
            AppRoutes.dashboardOrders,
            AppRoutes.dashboardSchedule,
            AppRoutes.dashboardAnalytics,
            AppRoutes.dashboardProfile,
          ][i],
        ),
        destinations: const [
          NavigationDestination(
            icon: Icon(Ionicons.apps_outline),
            selectedIcon: Icon(Ionicons.apps_outline),
            label: 'Overview',
          ),
          NavigationDestination(
            icon: Icon(Ionicons.calendar_outline),
            selectedIcon: Icon(Ionicons.calendar_outline),
            label: 'Bookings',
          ),
          NavigationDestination(
            icon: Icon(Ionicons.timer_outline),
            selectedIcon: Icon(Ionicons.timer_outline),
            label: 'Schedule',
          ),
          NavigationDestination(
            icon: Icon(Ionicons.bar_chart_outline),
            selectedIcon: Icon(Ionicons.bar_chart_outline),
            label: 'Analytics',
          ),
          NavigationDestination(
            icon: Icon(Ionicons.person_circle_outline),
            selectedIcon: Icon(Ionicons.person_circle_outline),
            label: 'My Business',
          ),
        ],
      ),
    );
  }

  int _index(BuildContext context) {
    final loc = GoRouterState.of(context).matchedLocation;
    if (loc.startsWith('/dashboard/orders')) return 1;
    if (loc.startsWith('/dashboard/schedule')) return 2;
    if (loc.startsWith('/dashboard/analytics')) return 3;
    if (loc.startsWith('/dashboard/profile')) return 4;
    return 0;
  }
}

class _AuthNotifierListenable extends ChangeNotifier {
  _AuthNotifierListenable(Ref ref) {
    ref.listen(authNotifierProvider, (_, _) => notifyListeners());
  }
}
