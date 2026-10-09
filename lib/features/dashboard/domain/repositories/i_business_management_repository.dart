import '../entities/business_profile.dart';
import '../entities/product.dart';
import '../../../../core/errors/failures.dart';
import '../../../discoveries/domain/entities/service.dart';

abstract class IBusinessManagementRepository {
  /// GET /api/business/profile
  Future<({BusinessProfile? profile, Failure? failure})> getMyProfile();

  BusinessProfile? getCachedProfile();

  /// POST /api/business/profile
  Future<({BusinessProfile? profile, Failure? failure})> createProfile({
    required String businessName,
    required String businessType,
    String? description,
    String? website,
    String? instagram,
    String? facebook,
    String? whatsapp,
  });

  /// PUT /api/business/profile
  Future<({BusinessProfile? profile, Failure? failure})> updateProfile({
    required String businessName,
    String? description,
    String? website,
    String? instagram,
    String? facebook,
    String? whatsapp,
    Map<String, dynamic>? businessHours,
  });

  /// GET /api/business/schedule
  Future<({List<ServiceAvailability>? schedule, Failure? failure})>
  getSchedule();

  /// POST /api/business/schedule
  Future<({List<ServiceAvailability>? schedule, Failure? failure})>
  updateSchedule(List<ServiceAvailability> schedule);

  /// GET /api/business/staff
  Future<({List<StaffMember>? staff, Failure? failure})> getStaff();

  /// POST /api/business/staff
  Future<({StaffMember? member, Failure? failure})> addStaff({
    required String name,
    String? email,
    String? phone,
    List<String>? specialties,
  });

  /// DELETE /api/business/staff/{id}
  Future<({bool? success, Failure? failure})> removeStaff(String staffId);

  /// GET /api/business/analytics
  Future<({AnalyticsSummary? analytics, Failure? failure})> getAnalytics();

  /// POST /api/subscription/pay
  Future<({bool? success, Failure? failure})> paySubscription({
    required String phone,
  });

  /// POST /api/business/services
  Future<({Service? service, Failure? failure})> addService({
    required String name,
    required String categoryId,
    required double price,
    int? durationMinutes,
    String? description,
  });

  /// GET /api/business/products
  Future<({List<Product>? products, Failure? failure})> getProducts();

  /// POST /api/business/products
  Future<({Product? product, Failure? failure})> addProduct({
    required String name,
    required String categoryId,
    required double price,
    required int stock,
    String? description,
  });

  /// POST /api/business/products/{id}/images (multipart)
  Future<({Product? product, Failure? failure})> uploadProductImages({
    required String productId,
    required List<String> imagePaths,
  });

  /// POST /api/business/services/{id}/images (multipart)
  Future<({Service? service, Failure? failure})> uploadServiceImages({
    required String serviceId,
    required List<String> imagePaths,
  });
}