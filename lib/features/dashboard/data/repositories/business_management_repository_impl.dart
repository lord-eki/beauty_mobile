import '../datasources/business_management_datasource.dart';
import '../../domain/entities/business_profile.dart';
import '../../domain/repositories/i_business_management_repository.dart';
import '../../../../core/errors/failures.dart';

class BusinessManagementRepositoryImpl
    implements IBusinessManagementRepository {
  const BusinessManagementRepositoryImpl(
      {required BusinessManagementDataSource dataSource})
      : _ds = dataSource;

  final BusinessManagementDataSource _ds;

  @override
  Future<({BusinessProfile? profile, Failure? failure})>
  getMyProfile() async {
    final r = await _ds.getMyProfile();
    if (r.failure != null) return (profile: null, failure: r.failure);
    return (profile: r.profile!.toEntity(), failure: null);
  }

  @override
  Future<({BusinessProfile? profile, Failure? failure})> updateProfile({
    required String businessName,
    String? description,
    String? website,
    String? instagram,
    String? facebook,
    String? whatsapp,
    Map<String, dynamic>? businessHours,
  }) async {
    final r = await _ds.updateProfile({
      'business_name': businessName,
      if (description   != null) 'description':    description,
      if (website       != null) 'website':         website,
      if (instagram     != null) 'instagram':       instagram,
      if (facebook      != null) 'facebook':        facebook,
      if (whatsapp      != null) 'whatsapp':        whatsapp,
      if (businessHours != null) 'business_hours':  businessHours,
    });
    if (r.failure != null) return (profile: null, failure: r.failure);
    return (profile: r.profile!.toEntity(), failure: null);
  }

  @override
  Future<({List<ServiceAvailability>? schedule, Failure? failure})>
  getSchedule() async {
    final r = await _ds.getSchedule();
    if (r.failure != null) return (schedule: null, failure: r.failure);
    return (
    schedule: r.schedule!.map((s) => s.toEntity()).toList(),
    failure:  null,
    );
  }

  @override
  Future<({List<ServiceAvailability>? schedule, Failure? failure})>
  updateSchedule(List<ServiceAvailability> schedule) async {
    final r = await _ds.updateSchedule(
      schedule
          .map((s) => {
        if (s.id != null) 'id': s.id,
        'day_of_week':  s.dayOfWeek,
        'start_time':   s.startTime,
        'end_time':     s.endTime,
        'is_available': s.isAvailable,
      })
          .toList(),
    );
    if (r.failure != null) return (schedule: null, failure: r.failure);
    return (
    schedule: r.schedule!.map((s) => s.toEntity()).toList(),
    failure:  null,
    );
  }

  @override
  Future<({List<StaffMember>? staff, Failure? failure})> getStaff() async {
    final r = await _ds.getStaff();
    if (r.failure != null) return (staff: null, failure: r.failure);
    return (staff: r.staff!.map((s) => s.toEntity()).toList(), failure: null);
  }

  @override
  Future<({StaffMember? member, Failure? failure})> addStaff({
    required String name,
    String? email,
    String? phone,
    List<String>? specialties,
  }) async {
    final r = await _ds.addStaff({
      'name': name,
      if (email      != null) 'email':      email,
      if (phone      != null) 'phone':      phone,
      if (specialties != null) 'specialties': specialties,
    });
    if (r.failure != null) return (member: null, failure: r.failure);
    return (member: r.member!.toEntity(), failure: null);
  }

  @override
  Future<({bool? success, Failure? failure})> removeStaff(
      String staffId) async {
    final r = await _ds.removeStaff(staffId);
    return (success: r.success, failure: r.failure);
  }

  @override
  Future<({AnalyticsSummary? analytics, Failure? failure})>
  getAnalytics() async {
    final r = await _ds.getAnalytics();
    if (r.failure != null) return (analytics: null, failure: r.failure);
    return (analytics: r.analytics!.toEntity(), failure: null);
  }

  @override
  Future<({bool? success, Failure? failure})> paySubscription({
    required String phone,
  }) async {
    final r = await _ds.paySubscription(phone);
    return (success: r.success, failure: r.failure);
  }
}