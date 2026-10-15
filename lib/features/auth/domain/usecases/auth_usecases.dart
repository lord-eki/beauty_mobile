import '../entities/user.dart';
import '../repositories/i_auth_repository.dart';
import '../../../../core/errors/failures.dart';

class LoginUseCase {
  const LoginUseCase(this._repository);
  final IAuthRepository _repository;

  Future<({User? user, Failure? failure})> call({
    required String email,
    required String password,
  }) {
    return _repository.login(email: email, password: password);
  }
}

class RegisterUseCase {
  const RegisterUseCase(this._repository);
  final IAuthRepository _repository;

  Future<({User? user, Failure? failure})> call({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
    required String userType,
  }) {
    return _repository.register(
      firstName: firstName,
      lastName: lastName,
      email: email,
      phone: phone,
      password: password,
      userType: userType,
    );
  }
}

class LogoutUseCase {
  const LogoutUseCase(this._repository);
  final IAuthRepository _repository;

  Future<({bool? success, Failure? failure})> call() {
    return _repository.logout();
  }
}

class RestoreSessionUseCase {
  const RestoreSessionUseCase(this._repository);
  final IAuthRepository _repository;

  Future<({User? user, Failure? failure})> call() {
    return _repository.restoreSession();
  }
}

class ForgotPasswordUseCase {
  const ForgotPasswordUseCase(this._repository);
  final IAuthRepository _repository;

  Future<({bool? success, Failure? failure})> call({required String email}) {
    return _repository.forgotPassword(email: email);
  }
}

//  Reset password 

class ResetPasswordUseCase {
  const ResetPasswordUseCase(this._repository);
  final IAuthRepository _repository;

  Future<({bool? success, Failure? failure})> call({
    required String token,
    required String email,
    required String newPassword,
  }) {
    return _repository.resetPassword(
      token: token,
      email: email,
      newPassword: newPassword,
    );
  }
}

//  Verify phone 

class VerifyPhoneUseCase {
  const VerifyPhoneUseCase(this._repository);
  final IAuthRepository _repository;

  Future<({bool? success, Failure? failure})> call({
    required String phone,
    required String otp,
  }) {
    return _repository.verifyPhone(phone: phone, otp: otp);
  }
}

class ResendOtpUseCase {
  const ResendOtpUseCase(this._repository);
  final IAuthRepository _repository;

  Future<({bool? success, Failure? failure})> call({required String phone}) {
    return _repository.resendOtp(phone: phone);
  }
}

//  Verify email 
class ResendEmailVerificationUsecase {
  const ResendEmailVerificationUsecase(this._repository);
  final IAuthRepository _repository;

  Future<({bool? success , Failure? failure})> call(){
    return _repository.resendEmailVerification();
  }

  
}

// Update profile
  class UpdateUserProfileUseCase{
    const UpdateUserProfileUseCase(this._repository);
    final IAuthRepository _repository;

    Future<({User? user, Failure? failure})> call({required String firstName, required String lastName, required phone}) => _repository.updateProfile(firstName: firstName, lastName: lastName, phone: phone);
  }