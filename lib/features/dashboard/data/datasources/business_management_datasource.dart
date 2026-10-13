import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../discoveries/domain/entities/listing.dart';
import '../../domain/entities/subscription_info.dart';
import '../models/dashboard_models.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failures.dart';

class BusinessManagementDataSource {
  const BusinessManagementDataSource(this._dio);
  final Dio _dio;

  Future<({BusinessProfileModel? profile, Failure? failure})>
  getMyProfile() async {
    try {

      final res = await _dio.get('/business/profile');
      if (kDebugMode) {
        print('BUSINESS PROFILE RESPONSE: ${res.data}');
      }
      final raw = res.data['data'];
      final data = raw is List
          ? Map<String, dynamic>.from(raw.first as Map)
          : Map<String, dynamic>.from(raw as Map);
      return (profile: BusinessProfileModel.fromJson(data), failure: null);
    } on DioException catch (e) {
      if (kDebugMode) {
        print('Business profile error 1: ${e.toString()}');
      }
      return (profile: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (profile: null, failure: UnknownFailure(e.toString()));
    }
  }

  Future<({BusinessProfileModel? profile, Failure? failure})> createProfile(
    Map<String, dynamic> data,
  ) async {
    try {
      final res = await _dio.post('/business/profile', data: data);
      final result = res.data['data'] as Map<String, dynamic>;
      return (profile: BusinessProfileModel.fromJson(result), failure: null);
    } on DioException catch (e) {
      return (profile: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (profile: null, failure: UnknownFailure(e.toString()));
    }
  }

  Future<({BusinessProfileModel? profile, Failure? failure})> updateProfile(
    Map<String, dynamic> data,
  ) async {
    try {
      final res = await _dio.put('/business/profile', data: data);
      final result = res.data['data'] as Map<String, dynamic>;
      return (profile: BusinessProfileModel.fromJson(result), failure: null);
    } on DioException catch (e) {
      return (profile: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (profile: null, failure: UnknownFailure(e.toString()));
    }
  }

  Future<({List<AvailabilityModel>? schedule, Failure? failure})>
  getSchedule() async {
    try {
      final res = await _dio.get('/business/schedule');
      final list = res.data['data'] as List;
      return (
        schedule: list
            .map(
              (e) => AvailabilityModel.fromJson(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .toList(),
        failure: null,
      );
    } on DioException catch (e) {
      return (schedule: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (schedule: null, failure: UnknownFailure(e.toString()));
    }
  }

  Future<({List<AvailabilityModel>? schedule, Failure? failure})>
  updateSchedule(List<Map<String, dynamic>> scheduleData) async {
    try {
      final res = await _dio.post(
        '/business/schedule',
        data: {'slots': scheduleData},
      );
      final list = res.data['data'] as List;
      return (
        schedule: list
            .map(
              (e) => AvailabilityModel.fromJson(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .toList(),
        failure: null,
      );
    } on DioException catch (e) {
      return (schedule: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (schedule: null, failure: UnknownFailure(e.toString()));
    }
  }

  Future<({List<StaffModel>? staff, Failure? failure})> getStaff() async {
    try {
      final res = await _dio.get('/business/staff');
      final list = res.data['data'] as List;
      return (
        staff: list
            .map(
              (e) => StaffModel.fromJson(Map<String, dynamic>.from(e as Map)),
            )
            .toList(),
        failure: null,
      );
    } on DioException catch (e) {
      return (staff: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (staff: null, failure: UnknownFailure(e.toString()));
    }
  }

  Future<({StaffModel? member, Failure? failure})> addStaff(
    Map<String, dynamic> data,
  ) async {
    try {
      final res = await _dio.post('/business/staff', data: data);
      final result = res.data['data'] as Map<String, dynamic>;
      return (member: StaffModel.fromJson(result), failure: null);
    } on DioException catch (e) {
      return (member: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (member: null, failure: UnknownFailure(e.toString()));
    }
  }

  Future<({bool success, Failure? failure})> removeStaff(String staffId) async {
    try {
      await _dio.delete('/business/staff/$staffId');
      return (success: true, failure: null);
    } on DioException catch (e) {
      return (success: false, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (success: false, failure: UnknownFailure(e.toString()));
    }
  }

  Future<({AnalyticsModel? analytics, Failure? failure})> getAnalytics() async {
    try {
      final res = await _dio.get('/business/analytics');
      final data = res.data['data'] as Map<String, dynamic>;
      return (analytics: AnalyticsModel.fromJson(data), failure: null);
    } on DioException catch (e) {
      return (analytics: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (analytics: null, failure: UnknownFailure(e.toString()));
    }
  }

  Future<({bool success, Failure? failure})> paySubscription(
    String phone,
  ) async {
    try {
      await _dio.post('/subscription/pay', data: {'phone': phone});
      return (success: true, failure: null);
    } on DioException catch (e) {
      return (success: false, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (success: false, failure: UnknownFailure(e.toString()));
    }
  }

  Future<({Map<String, dynamic>? service, Failure? failure})> addService(
    Map<String, dynamic> data,
  ) async {
    try {
      final res = await _dio.post('/business/services', data: data);
      return (service: res.data['data'] as Map<String, dynamic>, failure: null);
    } on DioException catch (e) {
      return (service: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (service: null, failure: UnknownFailure(e.toString()));
    }
  }

  // GET /subscription/status — plan price + free-listing quota
  Future<({SubscriptionInfo? info, Failure? failure})> getSubscriptionInfo() async {
    try {
      final res = await _dio.get('/subscription/status');
      return (
        info: SubscriptionInfo.fromJson(
            Map<String, dynamic>.from(res.data['data'] as Map)),
        failure: null,
      );
    } on DioException catch (e) {
      return (info: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (info: null, failure: UnknownFailure(e.toString()));
    }
  }

  // ── Services: list / update / delete ──────────────────────────────────────

  /// GET /business/services — ALL of the owner's services (incl. inactive).
  Future<({List<Listing>? services, Failure? failure})> getServices() async {
    try {
      final res = await _dio.get('/business/services');
      final list = (res.data['data'] as List)
          .map((e) => Listing.fromService(Map<String, dynamic>.from(e as Map)))
          .toList();
      return (services: list, failure: null);
    } on DioException catch (e) {
      return (services: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (services: null, failure: UnknownFailure(e.toString()));
    }
  }

  Future<({Map<String, dynamic>? service, Failure? failure})> updateService(
    String id,
    Map<String, dynamic> data,
  ) async {
    try {
      final res = await _dio.put('/business/services/$id', data: data);
      return (service: res.data['data'] as Map<String, dynamic>, failure: null);
    } on DioException catch (e) {
      return (service: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (service: null, failure: UnknownFailure(e.toString()));
    }
  }

  Future<({bool success, Failure? failure})> deleteService(String id) async {
    try {
      await _dio.delete('/business/services/$id');
      return (success: true, failure: null);
    } on DioException catch (e) {
      return (success: false, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (success: false, failure: UnknownFailure(e.toString()));
    }
  }

  Future<({bool success, Failure? failure})> deleteServiceImage(
      String id, int index) async {
    try {
      await _dio.delete('/business/services/$id/images/$index');
      return (success: true, failure: null);
    } on DioException catch (e) {
      return (success: false, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (success: false, failure: UnknownFailure(e.toString()));
    }
  }

  // ── Products: update / delete ─────────────────────────────────────────────

  Future<({Map<String, dynamic>? product, Failure? failure})> updateProduct(
    String id,
    Map<String, dynamic> data,
  ) async {
    try {
      final res = await _dio.put('/business/products/$id', data: data);
      return (product: res.data['data'] as Map<String, dynamic>, failure: null);
    } on DioException catch (e) {
      return (product: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (product: null, failure: UnknownFailure(e.toString()));
    }
  }

  Future<({bool success, Failure? failure})> deleteProduct(String id) async {
    try {
      await _dio.delete('/business/products/$id');
      return (success: true, failure: null);
    } on DioException catch (e) {
      return (success: false, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (success: false, failure: UnknownFailure(e.toString()));
    }
  }

  Future<({bool success, Failure? failure})> deleteProductImage(
      String id, int index) async {
    try {
      await _dio.delete('/business/products/$id/images/$index');
      return (success: true, failure: null);
    } on DioException catch (e) {
      return (success: false, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (success: false, failure: UnknownFailure(e.toString()));
    }
  }

  Future<({List<Map<String, dynamic>>? products, Failure? failure})>
  getProducts() async {
    try {
      final res = await _dio.get('/business/products');
      final list = (res.data['data'] as List).cast<Map<String, dynamic>>();
      return (products: list, failure: null);
    } on DioException catch (e) {
      return (products: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (products: null, failure: UnknownFailure(e.toString()));
    }
  }

  Future<({Map<String, dynamic>? product, Failure? failure})> addProduct(
    Map<String, dynamic> data,
  ) async {
    try {
      final res = await _dio.post('/business/products', data: data);
      return (product: res.data['data'] as Map<String, dynamic>, failure: null);
    } on DioException catch (e) {
      return (product: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (product: null, failure: UnknownFailure(e.toString()));
    }
  }


    Future<({Map<String, dynamic>? product, Failure? failure})>
      uploadProductImages(String productId, List<String> imagePaths) async {
    try {
    
      final formData = FormData.fromMap({
        'images[]': [
          for (final path in imagePaths) await MultipartFile.fromFile(path),
        ],
      });
      final res = await _dio.post(
        '/business/products/$productId/images',
        data: formData,
      );
      return (product: res.data['data'] as Map<String, dynamic>, failure: null);
    } on DioException catch (e) {
      return (product: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (product: null, failure: UnknownFailure(e.toString()));
    }
  }

  Future<({Map<String, dynamic>? service, Failure? failure})>
      uploadServiceImages(String serviceId, List<String> imagePaths) async {
    try {

      final formData = FormData.fromMap({
        'images[]': [
          for (final path in imagePaths) await MultipartFile.fromFile(path),
        ],
      });
      final res = await _dio.post(
        '/business/services/$serviceId/images',
        data: formData,
      );
      final serviceMap = res.data['data']['service'] as Map<String, dynamic>;
      return (service: serviceMap, failure: null);
    } on DioException catch (e) {
      return (service: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (service: null, failure: UnknownFailure(e.toString()));
    }
  }

  
}