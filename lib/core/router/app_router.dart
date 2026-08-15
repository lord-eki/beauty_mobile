import '../../features/appointments/domain/entities/service_booking_args.dart';
import '../../features/appointments/presentation/screens/appointment_detail_screen.dart';
import '../../features/appointments/presentation/screens/availability_screen.dart';
import '../../features/appointments/presentation/screens/confirm_booking_screen.dart';
import '../../features/appointments/presentation/screens/my_appointment_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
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
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String verifyOtp = '/auth/verify-otp';
  static const String resetPwd = '/auth/reset-password';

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

final appRouterProvider = Provider<GoRouter>((ref) {
  final isAuthenticated = ref.watch(isAuthenticatedProvider);
  final isProvider = ref.watch(isProviderUserProvider);
  final authState = ref.watch(authNotifierProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final isOnAuth = state.matchedLocation.startsWith('/auth');
      final isOnSplash = state.matchedLocation == AppRoutes.splash;

      // still loading session, stay on splash
      if (authState is AuthInitial || authState is AuthLoading) {
        return isOnSplash ? null : AppRoutes.splash;
      }

      if (!isAuthenticated) {
        if (isOnAuth) return null;
        return AppRoutes.login;
      }

      if (isAuthenticated) {
        if (isOnAuth || isOnSplash) {
          return isProvider ? AppRoutes.dashboard : AppRoutes.home;
        }
      }

      return null;
    },
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (_, _) => const OnboardingScreen(),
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
        path: AppRoutes.resetPwd,
        builder: (_, _) => const ResetPasswordScreen(),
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
          GoRoute(path: AppRoutes.inbox, builder: (_, _) => const InboxScreen()),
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
          final service = state.extra as Service?;
          return ServiceDetailScreen(
            serviceId: state.pathParameters['serviceId']!,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.productDetail,
        builder: (_, state) => ProductDetailScreen(
          productId: state.pathParameters['productId']!,
        ),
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
        builder: (_, state) => OrderDetailScreen(
          orderId: state.pathParameters['orderId']!,
        ),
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
            path: AppRoutes.dashboardAnalytics,
            builder: (_, _) => const DashboardAnalyticsScreen(),
          ),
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
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.search_outlined),
              selectedIcon: Icon(Icons.search),
              label: 'Discover'),
          NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month),
              label: 'Bookings'),
          NavigationDestination(
              icon: Icon(Icons.chat_bubble_outline),
              selectedIcon: Icon(Icons.chat_bubble),
              label: 'Chat'),
          NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile'),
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

class _DashboardShell extends StatelessWidget {
  const _DashboardShell({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Overview'),
          NavigationDestination(
              icon: Icon(Icons.spa_outlined),
              selectedIcon: Icon(Icons.spa),
              label: 'Services'),
          NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month),
              label: 'Schedule'),
          NavigationDestination(
              icon: Icon(Icons.shopping_bag_outlined),
              selectedIcon: Icon(Icons.shopping_bag),
              label: 'Orders'),
          NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart),
              label: 'Analytics'),
        ],
        onDestinationSelected: (index) {
          final routes = [
            AppRoutes.dashboard,
            AppRoutes.dashboardServices,
            AppRoutes.dashboardSchedule,
            AppRoutes.dashboardOrders,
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
    if (location.startsWith('/dashboard/services')) return 1;
    if (location.startsWith('/dashboard/schedule')) return 2;
    if (location.startsWith('/dashboard/orders')) return 3;
    if (location.startsWith('/dashboard/analytics')) return 4;
    return 0;
  }
}