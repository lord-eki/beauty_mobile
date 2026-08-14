import 'package:dio/dio.dart';
import '../models/dashboard_models.dart';
import '../../domain/entities/business_profile.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failures.dart';

class BusinessManagementDataSource {
  const BusinessManagementDataSource(this._dio);
  final Dio _dio;

  Future<({BusinessProfileModel? profile, Failure? failure})>
  getMyProfile() async {
    try {
      final res  = await _dio.get('/business/profile');
      final data = res.data['data'] as Map<String, dynamic>;
      return (profile: BusinessProfileModel.fromJson(data), failure: null);
    } on DioException catch (e) {
      return (profile: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (profile: null, failure: UnknownFailure(e.toString()));
    }
  }

  Future<({BusinessProfileModel? profile, Failure? failure})>
  updateProfile(Map<String, dynamic> data) async {
    try {
      final res    = await _dio.put('/business/profile', data: data);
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
      final res  = await _dio.get('/business/schedule');
      final list = res.data['data'] as List;
      return (
      schedule: list
          .map((e) => AvailabilityModel.fromJson(
        Map<String, dynamic>.from(e as Map),
      ))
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
      final res  = await _dio.post('/business/schedule',
          data: {'schedule': scheduleData});
      final list = res.data['data'] as List;
      return (
      schedule: list
          .map((e) => AvailabilityModel.fromJson(
        Map<String, dynamic>.from(e as Map),
      ))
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
      final res  = await _dio.get('/business/staff');
      final list = res.data['data'] as List;
      return (
      staff: list
          .map((e) => StaffModel.fromJson(
        Map<String, dynamic>.from(e as Map),
      ))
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
      Map<String, dynamic> data) async {
    try {
      final res    = await _dio.post('/business/staff', data: data);
      final result = res.data['data'] as Map<String, dynamic>;
      return (member: StaffModel.fromJson(result), failure: null);
    } on DioException catch (e) {
      return (member: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (member: null, failure: UnknownFailure(e.toString()));
    }
  }

  Future<({bool success, Failure? failure})> removeStaff(
      String staffId) async {
    try {
      await _dio.delete('/business/staff/$staffId');
      return (success: true, failure: null);
    } on DioException catch (e) {
      return (success: false, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (success: false, failure: UnknownFailure(e.toString()));
    }
  }

  Future<({AnalyticsModel? analytics, Failure? failure})>
  getAnalytics() async {
    try {
      final res  = await _dio.get('/business/analytics');
      final data = res.data['data'] as Map<String, dynamic>;
      return (analytics: AnalyticsModel.fromJson(data), failure: null);
    } on DioException catch (e) {
      return (analytics: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (analytics: null, failure: UnknownFailure(e.toString()));
    }
  }

  Future<({bool success, Failure? failure})> paySubscription(
      String phone) async {
    try {
      await _dio.post('/subscription/pay', data: {'phone': phone});
      return (success: true, failure: null);
    } on DioException catch (e) {
      return (success: false, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (success: false, failure: UnknownFailure(e.toString()));
    }
  }
}