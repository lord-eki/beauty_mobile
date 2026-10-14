import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/network/dio_client.dart';

// ── Secure storage ────────────────────────────────────────────────────────────

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage(
    // ignore: deprecated_member_use
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );
});


final dioProvider = Provider<Dio>((ref) {
  final storage = ref.watch(secureStorageProvider);
  return createDio(storage);
});

final sharedPrefsProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPrefsProvider must be overridden in ProviderScope. '
        'Did you forget to pass the override in main.dart?',
  );
});


final userBoxProvider = Provider<Box<dynamic>>(
      (ref) => Hive.box(AppConstants.hiveBoxUser),
);

final businessesBoxProvider = Provider<Box<dynamic>>(
      (ref) => Hive.box(AppConstants.hiveBoxBusinesses),
);

final categoriesBoxProvider = Provider<Box<dynamic>>(
      (ref) => Hive.box(AppConstants.hiveBoxCategories),
);

final appointmentsBoxProvider = Provider<Box<dynamic>>(
      (ref) => Hive.box(AppConstants.hiveBoxAppointments),
);

final chatQueueBoxProvider = Provider<Box<dynamic>>(
      (ref) => Hive.box(AppConstants.hiveBoxChatQueue),
);