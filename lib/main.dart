import 'package:beauty_app/shared/widgets/gradient_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'features/auth/presentation/providers/auth_providers.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'core/constants/app_constants.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'shared/providers/core_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();

  // Keep the native splash (your logo) on screen until the session is
  // restored, so the user never sees the default Flutter screen.
  FlutterNativeSplash.preserve(widgetsBinding: binding);
  // Safety net: never trap the user on the splash if the network is slow.
  Future.delayed(const Duration(seconds: 3), FlutterNativeSplash.remove);

  await Hive.initFlutter();
  await Future.wait([
    Hive.openBox<dynamic>(AppConstants.hiveBoxUser),
    Hive.openBox<dynamic>(AppConstants.hiveBoxBusinesses),
    Hive.openBox<dynamic>(AppConstants.hiveBoxServices),
    Hive.openBox<dynamic>(AppConstants.hiveBoxCategories),
    Hive.openBox<dynamic>(AppConstants.hiveBoxAppointments),
    Hive.openBox<dynamic>(AppConstants.hiveBoxChatQueue),
    Hive.openBox<dynamic>(AppConstants.hiveBoxCart),
  ]);

  final prefs = await SharedPreferences.getInstance();

  await SentryFlutter.init(
        (options) {
      options.dsn = const String.fromEnvironment('SENTRY_DSN', defaultValue: '');
      options.tracesSampleRate = 0.2;
      options.environment = const String.fromEnvironment('ENV', defaultValue: 'development');
    },
    appRunner: () => runApp(
      ProviderScope(
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
        ],
        child: const BeautyMarketplaceApp(),
      ),
    ),
  );
}

class BeautyMarketplaceApp extends ConsumerWidget {
  const BeautyMarketplaceApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    // Release the native splash as soon as auth has been resolved.
    ref.listen<AuthState>(authNotifierProvider, (_, next) {
      if (next is! AuthInitial) FlutterNativeSplash.remove();
    });

    final themeMode = ref.watch(_themeModeProvider);

    return MaterialApp.router(
      title: 'Beauty Marketplace',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      themeMode: themeMode,
      routerConfig: router,
      builder: (context, child){
        return GradientBackground(child: child ?? const SizedBox.shrink());
      },
    );
  }
}


final _themeModeProvider = Provider<ThemeMode>((ref) {
  final prefs = ref.watch(sharedPrefsProvider);
  final stored = prefs.getString(AppConstants.prefThemeMode);
  return switch (stored) {
    'light'  => ThemeMode.light,
    'dark'   => ThemeMode.dark,
    _        => ThemeMode.system,
  };
});
