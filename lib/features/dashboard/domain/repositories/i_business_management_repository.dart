import '../entities/business_profile.dart';
import '../../../../core/errors/failures.dart';

abstract class IBusinessManagementRepository {
  /// GET /api/business/profile
  Future<({BusinessProfile? profile, Failure? failure})> getMyProfile();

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

  /// GET /api/business/analytics (custom endpoint you'll build in Laravel)
  Future<({AnalyticsSummary? analytics, Failure? failure})> getAnalytics();

  /// POST /api/subscription/pay
  Future<({bool? success, Failure? failure})> paySubscription({
    required String phone,
  });
}