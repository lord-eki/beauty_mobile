import 'package:beauty_app/core/errors/failures.dart';

import '../entities/user.dart';

abstract class IAuthRepository {
  Future<({User? user, Failure? failure})> login({
    required String email,
    required String password,
  });

  Future<({User? user, Failure? failure})> register({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
    required String userType,
  });

  Future<({bool? success, Failure? failure})> logout();

  Future<({User? user, Failure? failure})> restoreSession();

  Future<({bool? success, Failure? failure})> forgotPassword({
    required String email,
  });

  Future<({bool? success, Failure? failure})> verifyPhone({
    required String phone,
    required String otp,
  });

  Future<({bool? success, Failure? failure})> resetPassword({
    required String token,
    required String email,
    required String newPassword,
  });

  Future<({bool? success, Failure? failure})> resendOtp({
    required String phone,
  });

  Future<({bool? success , Failure? failure})> resendEmailVerification();

  Future<({User? user, Failure? failure})> updateProfile ({required String firstName,required String lastName,required String phone});
}
