import 'package:beauty_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:beauty_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:beauty_app/features/auth/domain/repositories/i_auth_repository.dart';
import 'package:beauty_app/features/auth/domain/usecases/auth_usecases.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../../../core/errors/failures.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../../../shared/providers/core_providers.dart';
import '../../domain/entities/user.dart';

final authRemoteDsProvider = Provider<AuthRemoteDatasource>((ref) {
  return AuthRemoteDatasource(ref.watch(dioProvider));
});

final authRepositoryProvider = Provider<IAuthRepository>((ref) {
  return AuthRepositoryImpl(
    remoteDataSource: ref.watch(authRemoteDsProvider),
    secureStorage: ref.watch(secureStorageProvider),
    userBox: ref.watch(userBoxProvider),
  );
});

final loginUseCaseProvider = Provider<LoginUseCase>(
  (ref) => LoginUseCase(ref.watch(authRepositoryProvider)),
);

final registerUseCaseProvider = Provider<RegisterUseCase>(
  (ref) => RegisterUseCase(ref.watch(authRepositoryProvider)),
);

final logoutUseCaseProvider = Provider<LogoutUseCase>(
  (ref) => LogoutUseCase(ref.watch(authRepositoryProvider)),
);

final restoreSessionUseCaseProvider = Provider<RestoreSessionUseCase>(
  (ref) => RestoreSessionUseCase(ref.watch(authRepositoryProvider)),
);

final forgotPasswordUseCaseProvider = Provider<ForgotPasswordUseCase>(
  (ref) => ForgotPasswordUseCase(ref.watch(authRepositoryProvider)),
);

final resetPasswordUseCaseProvider = Provider<ResetPasswordUseCase>(
  (ref) => ResetPasswordUseCase(ref.watch(authRepositoryProvider)),
);

final verifyPhoneUseCaseProvider = Provider<VerifyPhoneUseCase>(
  (ref) => VerifyPhoneUseCase(ref.watch(authRepositoryProvider)),
);

final resendOtpUseCaseProvider = Provider<ResendOtpUseCase>(
  (ref) => ResendOtpUseCase(ref.watch(authRepositoryProvider)),
);

final resendEmailVerificationUseCaseProvider =
    Provider<ResendEmailVerificationUsecase>(
      (ref) =>
          ResendEmailVerificationUsecase(ref.watch(authRepositoryProvider)),
    );

final updateUserProfileUseCaseProvider = Provider<UpdateUserProfileUseCase>(
  (ref) => UpdateUserProfileUseCase(ref.watch(authRepositoryProvider)),
);

/// The three possible states of auth.
sealed class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final User user;
  AuthAuthenticated(this.user);
}

class AuthUnauthenticated extends AuthState {}

class AuthError extends AuthState {
  final Failure failure;
  AuthError(this.failure);
}

final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>((
  ref,
) {
  return AuthNotifier(
    loginUseCase: ref.watch(loginUseCaseProvider),
    registerUseCase: ref.watch(registerUseCaseProvider),
    logoutUseCase: ref.watch(logoutUseCaseProvider),
    restoreSessionUseCase: ref.watch(restoreSessionUseCaseProvider),
    forgotPasswordUseCase: ref.watch(forgotPasswordUseCaseProvider),
    resetPasswordUseCase: ref.watch(resetPasswordUseCaseProvider),
    verifyPhoneUseCase: ref.watch(verifyPhoneUseCaseProvider),
    resendOtpUseCase: ref.watch(resendOtpUseCaseProvider),
    resendEmailVerificationUseCase: ref.watch(
      resendEmailVerificationUseCaseProvider,
    ),
    updateProfileUseCase: ref.watch(updateUserProfileUseCaseProvider),
  );
});

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier({
    required LoginUseCase loginUseCase,
    required RegisterUseCase registerUseCase,
    required LogoutUseCase logoutUseCase,
    required RestoreSessionUseCase restoreSessionUseCase,
    required ForgotPasswordUseCase forgotPasswordUseCase,
    required ResetPasswordUseCase resetPasswordUseCase,
    required VerifyPhoneUseCase verifyPhoneUseCase,
    required ResendOtpUseCase resendOtpUseCase,
    required ResendEmailVerificationUsecase resendEmailVerificationUseCase,
    required UpdateUserProfileUseCase updateProfileUseCase,
  }) : _login = loginUseCase,
       _register = registerUseCase,
       _logout = logoutUseCase,
       _restoreSession = restoreSessionUseCase,
       _forgotPassword = forgotPasswordUseCase,
       _resetPassword = resetPasswordUseCase,
       _verifyPhone = verifyPhoneUseCase,
       _resendOtp = resendOtpUseCase,
       _resendEmailVerification = resendEmailVerificationUseCase,
       _updateProfile = updateProfileUseCase,
       super(AuthInitial()) {
    SessionController.onSessionExpired = _handleSessionExpired;
    restoreSession();
  }

  final LoginUseCase _login;
  final RegisterUseCase _register;
  final LogoutUseCase _logout;
  final RestoreSessionUseCase _restoreSession;
  final ForgotPasswordUseCase _forgotPassword;
  final ResetPasswordUseCase _resetPassword;
  final VerifyPhoneUseCase _verifyPhone;
  final ResendOtpUseCase _resendOtp;
  final ResendEmailVerificationUsecase _resendEmailVerification;
  final UpdateUserProfileUseCase _updateProfile;

  User? get currentUser =>
      state is AuthAuthenticated ? (state as AuthAuthenticated).user : null;

  Future<void> restoreSession() async {
    try {
      final result = await _restoreSession();
      state = result.user != null
          ? AuthAuthenticated(result.user!)
          : AuthUnauthenticated();
    } catch (e) {
      debugPrint(' restoreSession failed: $e');
      state = AuthUnauthenticated();
    }
  }

  Future<void> login({required String email, required String password}) async {
    state = AuthLoading();

    debugPrint('LOGIN: starting for $email');

    final result = await _login(email: email, password: password);
    debugPrint('LOGIN: user = ${result.user}');
    debugPrint('LOGIN: failure = ${result.failure}');
    if (result.failure != null) {
      state = AuthError(result.failure!);
      return;
    }
    debugPrint('LOGIN: SUCCESS');
    state = AuthAuthenticated(result.user!);
  }

  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
    required String userType,
  }) async {
    state = AuthLoading();
    final result = await _register(
      firstName: firstName,
      lastName: lastName,
      email: email,
      phone: phone,
      password: password,
      userType: userType,
    );
    if (result.failure != null) {
      state = AuthError(result.failure!);
      return;
    }
    state = AuthAuthenticated(result.user!);
  }

  Future<void> logout() async {
    state = AuthUnauthenticated();
    await _logout();
  }

  void _handleSessionExpired() {
    if (state is AuthUnauthenticated) return;
    logout();
  }

  Future<Failure?> forgotPassword({required String email}) async {
    final result = await _forgotPassword(email: email);
    return result.failure;
  }

  Future<Failure?> resetPassword({
    required String token,
    required String email,
    required String newPassword,
  }) async {
    final result = await _resetPassword(
      token: token,
      email: email,
      newPassword: newPassword,
    );
    return result.failure;
  }

  Future<Failure?> verifyPhone({
    required String phone,
    required String otp,
  }) async {
    final result = await _verifyPhone(phone: phone, otp: otp);
    if (result.failure != null) return result.failure;

    if (state is AuthAuthenticated) {
      final updated = (state as AuthAuthenticated).user.copyWith(
        isPhoneVerified: true,
      );
      state = AuthAuthenticated(updated);
    }
    return null;
  }

  Future<Failure?> resendOtp({required String phone}) async {
    final result = await _resendOtp(phone: phone);
    return result.failure;
  }

  Future<Failure?> updateProfile({
    required String firstName,
    required String lastName,
    required String phone,
  }) async {
    final result = await _updateProfile(
      firstName: firstName,
      lastName: lastName,
      phone: phone,
    );
    if (result.failure != null) return result.failure;

    state = AuthAuthenticated(result.user!);
    return null;
  }

  Future<Failure?> resendEmailVerification() async {
    final result = await _resendEmailVerification();
    return result.failure;
  }

  void clearError() {
    if (state is AuthError) state = AuthUnauthenticated();
  }
}

final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authNotifierProvider) is AuthAuthenticated;
});

final currentUserProvider = Provider<User?>((ref) {
  final state = ref.watch(authNotifierProvider);
  return state is AuthAuthenticated ? state.user : null;
});

final isProviderUserProvider = Provider<bool>((ref) {
  return ref.watch(currentUserProvider)?.isProvider ?? false;
});
