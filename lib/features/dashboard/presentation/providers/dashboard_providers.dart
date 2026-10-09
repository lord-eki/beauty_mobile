import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../orders/domain/entities/order.dart';
import '../../data/datasources/business_management_datasource.dart';
import '../../data/repositories/business_management_repository_impl.dart';
import '../../domain/entities/business_profile.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/i_business_management_repository.dart';
import '../../domain/usecases/dashboard_usecases.dart';
import '../../../../core/errors/failures.dart';
import '../../../../shared/providers/core_providers.dart';
import '../../../appointments/presentation/providers/appointment_providers.dart';
import '../../../orders/presentation/providers/order_providers.dart';
import '../../../chat/presentation/providers/chat_providers.dart';
import '../../../discoveries/presentation/providers/discovery_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

// ── Dependency wiring ─────────────────────────────────────────────────────────

final businessMgmtDsProvider = Provider<BusinessManagementDataSource>(
      (ref) => BusinessManagementDataSource(ref.watch(dioProvider)),
);

final businessMgmtRepoProvider = Provider<IBusinessManagementRepository>(
      (ref) => BusinessManagementRepositoryImpl(
    dataSource: ref.watch(businessMgmtDsProvider),
    box: ref.watch(businessesBoxProvider),
    currentUserId: () => ref.read(currentUserProvider)?.id,
  ),
);

final getMyProfileUseCaseProvider = Provider<GetMyProfileUseCase>(
      (ref) => GetMyProfileUseCase(ref.watch(businessMgmtRepoProvider)),
);
final createProfileUseCaseProvider = Provider<CreateProfileUseCase>(
      (ref) => CreateProfileUseCase(ref.watch(businessMgmtRepoProvider)),
);
final updateProfileUseCaseProvider = Provider<UpdateProfileUseCase>(
      (ref) => UpdateProfileUseCase(ref.watch(businessMgmtRepoProvider)),
);
final getScheduleUseCaseProvider = Provider<GetScheduleUseCase>(
      (ref) => GetScheduleUseCase(ref.watch(businessMgmtRepoProvider)),
);
final updateScheduleUseCaseProvider = Provider<UpdateScheduleUseCase>(
      (ref) => UpdateScheduleUseCase(ref.watch(businessMgmtRepoProvider)),
);
final getStaffUseCaseProvider = Provider<GetStaffUseCase>(
      (ref) => GetStaffUseCase(ref.watch(businessMgmtRepoProvider)),
);
final addStaffUseCaseProvider = Provider<AddStaffUseCase>(
      (ref) => AddStaffUseCase(ref.watch(businessMgmtRepoProvider)),
);
final removeStaffUseCaseProvider = Provider<RemoveStaffUseCase>(
      (ref) => RemoveStaffUseCase(ref.watch(businessMgmtRepoProvider)),
);
final getAnalyticsUseCaseProvider = Provider<GetAnalyticsUseCase>(
      (ref) => GetAnalyticsUseCase(ref.watch(businessMgmtRepoProvider)),
);
final paySubscriptionUseCaseProvider = Provider<PaySubscriptionUseCase>(
      (ref) => PaySubscriptionUseCase(ref.watch(businessMgmtRepoProvider)),
);

final addServiceUseCaseProvider = Provider<AddServiceUseCase>(
      (ref) => AddServiceUseCase(ref.watch(businessMgmtRepoProvider)),
);
final addProductUseCaseProvider = Provider<AddProductUseCase>(
      (ref) => AddProductUseCase(ref.watch(businessMgmtRepoProvider)),
);
final getProductsUseCaseProvider = Provider<GetProductsUseCase>(
      (ref) => GetProductsUseCase(ref.watch(businessMgmtRepoProvider)),
);
final uploadProductImagesUseCaseProvider = Provider<UploadProductImagesUseCase>(
      (ref) => UploadProductImagesUseCase(ref.watch(businessMgmtRepoProvider)),
);
final uploadServiceImagesUseCaseProvider = Provider<UploadServiceImagesUseCase>(
      (ref) => UploadServiceImagesUseCase(ref.watch(businessMgmtRepoProvider)),
);


// ── Business profile ──────────────────────────────────────────────────────────

final myBusinessProfileProvider =
AsyncNotifierProvider<MyBusinessProfileNotifier, BusinessProfile>(
  MyBusinessProfileNotifier.new,
);

class MyBusinessProfileNotifier extends AsyncNotifier<BusinessProfile> {
  @override
  Future<BusinessProfile> build() async {
    // Stale-while-revalidate: show the cached profile instantly (works
    // offline), then refresh quietly in the background.
    final cached = ref.read(businessMgmtRepoProvider).getCachedProfile();
    if (cached != null) {
      Future.microtask(_refreshQuietly);
      return cached;
    }

    final result = await ref.read(getMyProfileUseCaseProvider).call();
    if (result.failure != null) throw result.failure!;
    return result.profile!;
  }

  Future<void> _refreshQuietly() async {
    final result = await ref.read(getMyProfileUseCaseProvider).call();
    if (!ref.mounted) return;
    // On failure keep showing the cached copy and stay silent.
    if (result.profile != null) state = AsyncData(result.profile!);
  }

  /// First-time setup. Only call this when the current state is an
  /// AsyncError carrying a NotFoundFailure (see _DashboardShell) — the
  /// backend rejects a second call for an account that already has one.
  Future<Failure?> createBusinessProfile({
    required String businessName,
    required String businessType,
    String? description,
    String? website,
    String? instagram,
    String? facebook,
    String? whatsapp,
  }) async {
    final result = await ref.read(createProfileUseCaseProvider).call(
      businessName: businessName,
      businessType: businessType,
      description:  description,
      website:      website,
      instagram:    instagram,
      facebook:     facebook,
      whatsapp:     whatsapp,
    );
    if (result.failure != null) return result.failure;
    state = AsyncData(result.profile!);
    return null;
  }

  Future<Failure?> updateBusinessProfile({
    required String businessName,
    String? description,
    String? website,
    String? instagram,
    String? facebook,
    String? whatsapp,
    Map<String, dynamic>? businessHours,
  }) async {
    final result = await ref.read(updateProfileUseCaseProvider).call(
      businessName:  businessName,
      description:   description,
      website:       website,
      instagram:     instagram,
      facebook:      facebook,
      whatsapp:      whatsapp,
      businessHours: businessHours,
    );
    if (result.failure != null) return result.failure;
    state = AsyncData(result.profile!);
    return null;
  }
}

// ── Schedule ──────────────────────────────────────────────────────────────────

final scheduleProvider =
AsyncNotifierProvider<ScheduleNotifier, List<ServiceAvailability>>(
  ScheduleNotifier.new,
);

class ScheduleNotifier extends AsyncNotifier<List<ServiceAvailability>> {
  @override
  Future<List<ServiceAvailability>> build() async {
    final result = await ref.read(getScheduleUseCaseProvider).call();
    if (result.failure != null) throw result.failure!;
    return result.schedule!;
  }

  Future<Failure?> save(List<ServiceAvailability> schedule) async {
    final result =
    await ref.read(updateScheduleUseCaseProvider).call(schedule);
    if (result.failure != null) return result.failure;
    state = AsyncData(result.schedule!);
    return null;
  }
}

// ── Products ──────────────────────────────────────────────────────────────────

final businessProductsProvider =
AsyncNotifierProvider<BusinessProductsNotifier, List<Product>>(
  BusinessProductsNotifier.new,
);

class BusinessProductsNotifier extends AsyncNotifier<List<Product>> {
  @override
  Future<List<Product>> build() async {
    final result = await ref.read(getProductsUseCaseProvider).call();
    if (result.failure != null) throw result.failure!;
    return result.products!;
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final result = await ref.read(getProductsUseCaseProvider).call();
      if (result.failure != null) throw result.failure!;
      return result.products!;
    });
  }
}

// ── Staff ─────────────────────────────────────────────────────────────────────

final staffProvider =
AsyncNotifierProvider<StaffNotifier, List<StaffMember>>(
  StaffNotifier.new,
);

class StaffNotifier extends AsyncNotifier<List<StaffMember>> {
  @override
  Future<List<StaffMember>> build() async {
    final result = await ref.read(getStaffUseCaseProvider).call();
    if (result.failure != null) throw result.failure!;
    return result.staff!;
  }

  Future<Failure?> add({
    required String name,
    String? email,
    String? phone,
    List<String>? specialties,
  }) async {
    final result = await ref.read(addStaffUseCaseProvider).call(
      name:        name,
      email:       email,
      phone:       phone,
      specialties: specialties,
    );
    if (result.failure != null) return result.failure;
    final current = state.value ?? [];
    state = AsyncData([...current, result.member!]);
    return null;
  }

  Future<Failure?> remove(String staffId) async {
    final previous = state.value ?? [];
    // Optimistic removal
    state = AsyncData(previous.where((s) => s.id != staffId).toList());
    final result =
    await ref.read(removeStaffUseCaseProvider).call(staffId);
    if (result.failure != null) {
      state = AsyncData(previous); // restore on failure
      return result.failure;
    }
    return null;
  }
}

// ── Services & Products ──────────────────────────────────────────────────────

final dashboardServicesProvider = Provider((ref) {
  final profile = ref.watch(myBusinessProfileProvider).value;
  if (profile == null) return const AsyncValue.loading();
  return ref.watch(businessDetailProvider(profile.id));
});


typedef SaveResult = ({bool created, Failure? failure});

class DashboardManagementNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<SaveResult> addService({
    required String name,
    required String categoryId,
    required double price,
    int? durationMinutes,
    String? description,
    List<String> imagePaths = const [],
  }) async {
    final created = await ref.read(addServiceUseCaseProvider).call(
      name: name,
      categoryId: categoryId,
      price: price,
      durationMinutes: durationMinutes,
      description: description,
    );
    if (created.failure != null) {
      return (created: false, failure: created.failure);
    }

    Failure? uploadFailure;
    if (imagePaths.isNotEmpty) {
      final uploaded = await ref.read(uploadServiceImagesUseCaseProvider).call(
        serviceId: created.service!.id,
        imagePaths: imagePaths,
      );
      uploadFailure = uploaded.failure;
    }

    // Refresh even if the upload failed — the service exists now.
    final profile = ref.read(myBusinessProfileProvider).value;
    if (profile != null) {
      ref.invalidate(businessDetailProvider(profile.id));
    }
    return (created: true, failure: uploadFailure);
  }

  Future<SaveResult> addProduct({
    required String name,
    required String categoryId,
    required double price,
    required int stock,
    String? description,
    List<String> imagePaths = const [],
  }) async {
    final created = await ref.read(addProductUseCaseProvider).call(
      name: name,
      categoryId: categoryId,
      price: price,
      stock: stock,
      description: description,
    );
    if (created.failure != null) {
      return (created: false, failure: created.failure);
    }

    Failure? uploadFailure;
    if (imagePaths.isNotEmpty) {
      final uploaded = await ref.read(uploadProductImagesUseCaseProvider).call(
        productId: created.product!.id,
        imagePaths: imagePaths,
      );
      uploadFailure = uploaded.failure;
    }

    ref.invalidate(businessProductsProvider);
    return (created: true, failure: uploadFailure);
  }
}

final dashboardManagementNotifierProvider = 
  NotifierProvider<DashboardManagementNotifier, void>(DashboardManagementNotifier.new);

// ── Analytics ─────────────────────────────────────────────────────────────────

final analyticsProvider =
AsyncNotifierProvider<AnalyticsNotifier, AnalyticsSummary>(
  AnalyticsNotifier.new,
);

class AnalyticsNotifier extends AsyncNotifier<AnalyticsSummary> {
  @override
  Future<AnalyticsSummary> build() async {
    final result = await ref.read(getAnalyticsUseCaseProvider).call();
    if (result.failure != null) throw result.failure!;
    return result.analytics!;
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final result = await ref.read(getAnalyticsUseCaseProvider).call();
      if (result.failure != null) throw result.failure!;
      return result.analytics!;
    });
  }
}


/// Count of today's appointments for the business
final todayAppointmentsCountProvider = Provider<int>((ref) {
  final appointments =
      ref.watch(businessAppointmentsProvider).value ?? [];
  final today = DateTime.now();
  return appointments
      .where((a) =>
  a.appointmentDate.year  == today.year &&
      a.appointmentDate.month == today.month &&
      a.appointmentDate.day   == today.day)
      .length;
});

/// Count of pending orders
final pendingOrdersCountProvider = Provider<int>((ref) {
  final orders = ref.watch(businessOrdersProvider).value ?? [];
  return orders
      .where((o) => o.status.isActive && !o.isPaid)
      .length;
});

/// Count of unread messages across all conversations
final unreadMessagesCountProvider = Provider<int>((ref) {
  final conversations =
      ref.watch(conversationsProvider).value ?? [];
  return conversations.fold<int>(
    0,
        (sum, c) => sum + c.unreadCount,
  );
});

/// Total revenue this month derived from orders
final monthlyRevenueProvider = Provider<double>((ref) {
  final analytics = ref.watch(analyticsProvider).value;
  return analytics?.totalRevenueThisMonth ?? 0;
});