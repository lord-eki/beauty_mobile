import 'package:beauty_app/core/core.dart';
import 'package:beauty_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:beauty_app/features/auth/data/models/user_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/i_auth_repository.dart';

class AuthRepositoryImpl implements IAuthRepository {

  final AuthRemoteDatasource _remote;
  final FlutterSecureStorage _storage;
  final Box<dynamic> _userBox;

  const AuthRepositoryImpl({
    required AuthRemoteDatasource remoteDataSource,
    required FlutterSecureStorage secureStorage,
    required Box<dynamic>  userBox,
}): _remote = remoteDataSource , _storage = secureStorage , _userBox = userBox ;


  @override
  Future<({User? user , Failure?  failure})> login ({required String email ,required String password}) async {
    final result = await _remote.login(email: email, password: password);
    if(result.failure != null) return (user: null , failure: result.failure);

    await _saveSession(user: result.user! , accessToken: result.accessToken! , refreshToken: result.refreshToken);

    return (user:result.user!.toEntity(),failure: null);
  }


  @override
  Future<({User? user, Failure? failure})> register({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
    required String userType,
  }) async {
    final result = await _remote.register(
      firstName: firstName,
      lastName:  lastName,
      email:     email,
      phone:     phone,
      password:  password,
      userType:  userType,
    );
    if (result.failure != null) return (user: null, failure: result.failure);

    await _saveSession(
      user:         result.user!,
      accessToken:  result.accessToken!,
      refreshToken: result.refreshToken,
    );

    return (user: result.user!.toEntity(), failure: null);
  }


  @override
  Future<({bool? success, Failure? failure})> logout() async {
    try {
      await _remote.logout().timeout(const Duration(seconds: 8));
    } catch (_) {
    }
    await _clearSession();
    return (success: true, failure: null);
  }


  @override
  Future<({User? user, Failure? failure})> restoreSession() async {
    final token = await _storage.read(key: AppConstants.keyAccessToken);

    if (token == null) return (user: null, failure: null);

    final cached = _getCachedUser();
    if (cached != null) {
      _remote.getProfile();
      return (user: cached, failure: null);
    }

    final result = await _remote.getProfile().timeout(
      const Duration(seconds: 10),
      onTimeout: () => (user: null, failure:  NetworkFailure('Request timed out.')),
    );

    if (result.failure != null) {
      await _clearSession();
      return (user: null, failure: null);
    }

    await _userBox.put('current_user', result.user!.toHive());


    return (user: result.user!.toEntity(), failure: null);
  }


  @override
  Future<({bool? success, Failure? failure})> forgotPassword({
    required String email,
  }) async {
    final result = await _remote.forgotPassword(email: email);
    return (success: result.success, failure: result.failure);
  }



  @override
  Future<({bool? success, Failure? failure})> resetPassword({
    required String token,
    required String email,
    required String newPassword,
  }) async {
    final result = await _remote.resetPassword(
      token: token, email: email, newPassword: newPassword,
    );
    return (success: result.success, failure: result.failure);
  }


  @override
  Future<({bool? success, Failure? failure})> verifyPhone({
    required String phone,
    required String otp,
  }) async {
    final result = await _remote.verifyPhone(phone: phone, otp: otp);
    if(result.failure == null){
      final fresh = await _remote.getProfile();
      if(fresh.user != null){
        await _userBox.put('current_user', fresh.user!.toHive());
      }
    }
    return (success: result.success, failure: result.failure);
  }


  @override
  Future<({bool? success, Failure? failure})> resendOtp({
    required String phone,
  }) async {
    final result = await _remote.resendOtp(phone: phone);
    return (success: result.success, failure: result.failure);
  }

  @override
  Future<({Failure? failure, bool? success})> resendEmailVerification() async{
    final result = await _remote.resendEmailVerification();
    return (success:result.success , failure: result.failure);
  }


  Future<void> _saveSession({
    required UserModel user,
    required String accessToken,
    String? refreshToken,
  }) async {
    await _storage.write(
      key: AppConstants.keyAccessToken,
      value: accessToken,
    );

    if (refreshToken != null) {
      await _storage.write(
        key: AppConstants.keyRefreshToken,
        value: refreshToken,
      );
    }

    await _storage.write(
      key: AppConstants.keyUserUuid,
      value: user.uuid,
    );

    await _userBox.put(
      'current_user',
      user.toHive(),
    );
  }

  Future<void> _clearSession() async {
    await Future.wait([
      _storage.deleteAll(),
      _userBox.clear(),
    ]);
  }

  User? _getCachedUser() {
    final raw = _userBox.get('current_user');
    if (raw == null) return null;
    try {
      final map = raw is List
          ? Map<dynamic, dynamic>.from(raw.first as Map)
          : Map<dynamic, dynamic>.from(raw as Map);
      return UserModel.fromHive(map).toEntity();
    } catch (e) {
      if (kDebugMode) {
        print('❌ _getCachedUser failed: $e');
      }
      return null;
    }
  }

  @override
  Future<({User? user , Failure? failure})> updateProfile({required String firstName, required String lastName, required String phone}) async{
      final result = await _remote.updateProfile(firstName: firstName, lastName: lastName, phone: phone);
      if(result.failure != null) return (user: null, failure: result.failure);

      await _userBox.put('current_user', result.user!.toHive());

      return (user: result.user!.toEntity(), failure: null);
  }

  

}