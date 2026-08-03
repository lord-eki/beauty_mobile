import 'package:beauty_app/core/core.dart';
import 'package:beauty_app/features/auth/data/models/user_model.dart';
import 'package:dio/dio.dart';

class AuthRemoteDatasource {
  final Dio _dio;

  const AuthRemoteDatasource(this._dio);


  //post /api/auth/login
  Future<({UserModel? user, String? accessToken, String? refreshToken, Failure? failure})> login ({required String email, required String password}) async {
    try{

      await Future.delayed(const Duration(seconds: 1));

      return (
      user: UserModel(
        id: '1',
        uuid: 'mock-uuid',
        email: email,
        phone: '0700000000',
        firstName: 'Brian',
        lastName: 'Lodeki',
        userType: 'customer',
        profileImage: null,
        emailVerifiedAt: DateTime.now().toIso8601String(),
        phoneVerifiedAt: DateTime.now().toIso8601String(),
        isActive: true,
        createdAt: DateTime.now().toIso8601String()
      ),
      accessToken: 'mock_access_token',
      refreshToken: 'mock_refresh_token',
      failure: null
      );
      // final response =  await _dio.post('/auth/login' , data: {'email': email, 'password' : password});
      // final data = response.data['data'] as Map<String, dynamic>;

      // return (
      // user: UserModel.fromJson(data['user'] as Map<String, dynamic>),
      // accessToken: data['access_token'] as String,
      // refreshToken: data['refresh_token'] as String,
      // failure: null
      // );

    } on DioException catch(e){
      return (user:null , accessToken: null , refreshToken: null , failure: AppException.fromDioError(e).failure);
    } catch(e){
      return (user:null , accessToken: null , refreshToken: null , failure: UnknownFailure(e.toString()));
    }
  }


  //post /api/auth/register
Future<({UserModel? user , String? accessToken , String? refreshToken , Failure? failure})> register({required String firstName, required String lastName , required String email, required String phone , required String password , required String userType}) async {
    try{
      final response = await _dio.post('/auth/register', data: {
        'first_name' : firstName,
        'last_name' : lastName,
        'email' : email,
        'phone' : phone,
        'password' : password,
        'password_confirmation' : password,
        'user_type' : userType
      });

      final data = response.data['data'] as Map<String, dynamic>;

      return (
      user: UserModel.fromJson(data['user'] as Map<String, dynamic>),
      accessToken: data['access_token'] as String,
      refreshToken: data['refresh_token'] as String,
      failure: null
      );
    } on DioException catch(e){
      return (user: null , accessToken: null , refreshToken: null,failure: AppException.fromDioError(e).failure);
    } catch(e){
      return (user: null , accessToken: null , refreshToken: null , failure: UnknownFailure(e.toString()));
    }
}

//post /api/auth/logout
Future<({bool success , Failure? failure})>logout() async {
    try {
      await _dio.post('/auth/logout');
      return (success: true , failure: null);

    } on DioException catch(e) {
      return (success: false, failure: AppException.fromDioError(e).failure);
    } catch(e) {
      return (success: false , failure: UnknownFailure(e.toString()));
    }
    }

    //get /api/user/profile
  Future<({UserModel? user, Failure? failure})> getProfile() async {
    try {
      final response = await _dio.get('/user/profile');
      final data = response.data['data'] as Map<String, dynamic>;
      return (user: UserModel.fromJson(data), failure: null);
    } on DioException catch (e) {
      return (user: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (user: null, failure: UnknownFailure(e.toString()));
    }
  }

  // POST /api/auth/forgot-password
  Future<({bool success, Failure? failure})> forgotPassword({
    required String email,
  }) async {
    try {
      await _dio.post('/auth/forgot-password', data: {'email': email});
      return (success: true, failure: null);
    } on DioException catch (e) {
      return (success: false, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (success: false, failure: UnknownFailure(e.toString()));
    }
  }

  // POST /api/auth/reset-password
  Future<({bool success, Failure? failure})> resetPassword({
    required String token,
    required String email,
    required String newPassword,
  }) async {
    try {
      await _dio.post('/auth/reset-password', data: {
        'token':                 token,
        'email':                 email,
        'password':              newPassword,
        'password_confirmation': newPassword,
      });
      return (success: true, failure: null);
    } on DioException catch (e) {
      return (success: false, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (success: false, failure: UnknownFailure(e.toString()));
    }
  }


  // POST /api/auth/verify-phone
  Future<({bool success, Failure? failure})> verifyPhone({
    required String phone,
    required String otp,
  }) async {
    try {
      await _dio.post('/auth/verify-phone', data: {'phone': phone, 'otp': otp});
      return (success: true, failure: null);
    } on DioException catch (e) {
      return (success: false, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (success: false, failure: UnknownFailure(e.toString()));
    }
  }

  // POST /api/auth/resend-otp
  Future<({bool success, Failure? failure})> resendOtp({
    required String phone,
  }) async {
    try {
      await _dio.post('/auth/verify-phone/resend', data: {'phone': phone});
      return (success: true, failure: null);
    } on DioException catch (e) {
      return (success: false, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (success: false, failure: UnknownFailure(e.toString()));
    }
  }




}