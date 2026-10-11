import 'package:hive_flutter/hive_flutter.dart';
import '../datasources/business_management_datasource.dart';
import '../models/dashboard_models.dart';
import '../../domain/entities/business_profile.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/i_business_management_repository.dart';
import '../../../../core/errors/failures.dart';
import '../../../discoveries/domain/entities/service.dart';
import '../../../discoveries/data/models/category_model.dart';

class BusinessManagementRepositoryImpl
    implements IBusinessManagementRepository {
  BusinessManagementRepositoryImpl({
    required BusinessManagementDataSource dataSource,
    required Box<dynamic> box,
    required String? Function() currentUserId,
  })  : _ds = dataSource,
        _box = box,
        _userId = currentUserId;

  final BusinessManagementDataSource _ds;
  final Box<dynamic> _box;
  final String? Function() _userId;

  // ── Profile cache (keyed per user so accounts never see each other's) ──────

  String? get _cacheKey {
    final id = _userId();
    return id == null ? null : 'my_profile_$id';
  }

  void _saveProfile(BusinessProfileModel m) {
    final k = _cacheKey;
    if (k != null) _box.put(k, m.toJson());
  }

  @override
  BusinessProfile? getCachedProfile() {
    final k = _cacheKey;
    final raw = k == null ? null : _box.get(k);
    if (raw == null) return null;
    try {
      return BusinessProfileModel.fromJson(
        Map<String, dynamic>.from(raw as Map),
      ).toEntity();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<({BusinessProfile? profile, Failure? failure})>
  getMyProfile() async {
    final r = await _ds.getMyProfile();
    if (r.failure != null) return (profile: null, failure: r.failure);
    _saveProfile(r.profile!);
    return (profile: r.profile!.toEntity(), failure: null);
  }

  @override
  Future<({BusinessProfile? profile, Failure? failure})> createProfile({
    required String businessName,
    required String businessType,
    String? description,
    String? website,
    String? instagram,
    String? facebook,
    String? whatsapp,
  }) async {
    final r = await _ds.createProfile({
      'business_name': businessName,
      'business_type': businessType,
      'description': description,
      'website': website,
      'instagram': instagram,
      'facebook': facebook,
      'whatsapp': whatsapp,
    });
    if (r.failure != null) return (profile: null, failure: r.failure);
    _saveProfile(r.profile!);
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
      'description': description,
      'website': website,
      'instagram': instagram,
      'facebook': facebook,
      'whatsapp': whatsapp,
      'business_hours': businessHours,
    });
    if (r.failure != null) return (profile: null, failure: r.failure);
    _saveProfile(r.profile!);
    return (profile: r.profile!.toEntity(), failure: null);
  }

  @override
  Future<({List<ServiceAvailability>? schedule, Failure? failure})>
  getSchedule() async {
    final r = await _ds.getSchedule();
    if (r.failure != null) return (schedule: null, failure: r.failure);
    return (
      schedule: r.schedule!.map((s) => s.toEntity()).toList(),
      failure: null,
    );
  }

  @override
  Future<({List<ServiceAvailability>? schedule, Failure? failure})>
  updateSchedule(List<ServiceAvailability> schedule) async {
    final r = await _ds.updateSchedule(
      schedule
          .map((s) => {
                if (s.id != null) 'id': s.id,
                'day_of_week': s.dayOfWeek,
                'start_time': s.startTime,
                'end_time': s.endTime,
                'is_available': s.isAvailable,
              })
          .toList(),
    );
    if (r.failure != null) return (schedule: null, failure: r.failure);
    return (
      schedule: r.schedule!.map((s) => s.toEntity()).toList(),
      failure: null,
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
      'email': email,
      'phone': phone,
      'specialties': specialties,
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

  @override
  Future<({Service? service, Failure? failure})> addService({
    required String name,
    required String categoryId,
    required double price,
    int? durationMinutes,
    String? description,
  }) async {
    final r = await _ds.addService({
      'name': name,
      'category_id': categoryId,
      'price_min': price,
      'price_max': price,
      'duration_minutes': durationMinutes,
      'description': description,
    });
    if (r.failure != null) return (service: null, failure: r.failure);
    
        if (r.failure != null) return (service: null, failure: r.failure);

    return (service: _serviceFromMap(r.service!), failure: null);
  }

  @override
  Future<({Service? service, Failure? failure})> uploadServiceImages({
    required String serviceId,
    required List<String> imagePaths,
  }) async {
    final r = await _ds.uploadServiceImages(serviceId, imagePaths);
    if (r.failure != null) return (service: null, failure: r.failure);
    return (service: _serviceFromMap(r.service!), failure: null);
  }

  @override
  Future<({Product? product, Failure? failure})> uploadProductImages({
    required String productId,
    required List<String> imagePaths,
  }) async {
    final r = await _ds.uploadProductImages(productId, imagePaths);
    if (r.failure != null) return (product: null, failure: r.failure);
    return (product: Product.fromJson(r.product!), failure: null);
  }

  Service _serviceFromMap(Map<String, dynamic> m) => Service(
        id: m['id'].toString(),
        businessProfileId: m['business_profile_id'].toString(),
        name: m['name'] as String,
        description: m['description'] as String?,
        priceMin: ((m['price_min'] ?? m['price']) as num?)?.toDouble(),
        priceMax: ((m['price_max'] ?? m['price']) as num?)?.toDouble(),
        durationMinutes: m['duration_minutes'] as int?,
        category: CategoryModel.fromJson(m['category']).toEntity(),
        images: (m['images'] as List?)?.map((e) => e.toString()).toList() ?? [],
        isActive: m['is_active'] as bool? ?? true,
        isHomeService: m['is_home_service'] as bool? ?? false,
      );
  

  @override
  Future<({List<Product>? products, Failure? failure})> getProducts() async {
    final r = await _ds.getProducts();
    if (r.failure != null) return (products: null, failure: r.failure);
    return (
      products: r.products!.map(Product.fromJson).toList(),
      failure: null,
    );
  }

  @override
  Future<({Product? product, Failure? failure})> addProduct({
    required String name,
    required String categoryId,
    required double price,
    required int stock,
    String? description,
  }) async {
    final r = await _ds.addProduct({
      'name': name,
      'category_id': categoryId,
      'price': price,
      'stock_quantity': stock,
      'description': description,
    });
    if (r.failure != null) return (product: null, failure: r.failure);
    return (product: Product.fromJson(r.product!), failure: null);
  }
}