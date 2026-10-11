import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons_plus/ionicons_plus.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_widgets.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/router/auth_navigation.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/validators.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey       = GlobalKey<FormState>();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl  = TextEditingController();
  final _emailCtrl     = TextEditingController();
  final _phoneCtrl     = TextEditingController();
  final _passwordCtrl  = TextEditingController();
  final _confirmCtrl   = TextEditingController();

  String _userType = 'customer';
  Map<String, List<String>> _validationErrors = {};

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _validationErrors = {});
    if (!(_formKey.currentState?.validate() ?? false)) return;

    await ref.read(authNotifierProvider.notifier).register(
      firstName: _firstNameCtrl.text.trim(),
      lastName:  _lastNameCtrl.text.trim(),
      email:     _emailCtrl.text.trim(),
      phone:     _phoneCtrl.text.trim(),
      password:  _passwordCtrl.text,
      userType:  _userType,
    );

    if (!mounted) return;
    final state = ref.read(authNotifierProvider);

    if (state is AuthError) {
      final failure = state.failure;
      if (failure is ValidationFailure) {
        setState(() => _validationErrors = failure.errors);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(failure.message),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
        ref.read(authNotifierProvider.notifier).clearError();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // When registration succeeds: return to where the user was (and let the
    // caller continue) or open the business dashboard.
    ref.listen<AuthState>(authNotifierProvider, (prev, next) {
      if (next is AuthAuthenticated && prev is! AuthAuthenticated) {
        handleAuthSuccess(context, next.user);
      }
    });

    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState is AuthLoading;
    final theme     = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.warmWhite,
      body: Column(
        children: [
          _RegisterHeader(isLoading: isLoading),
          Expanded(
            child: Transform.translate(
              offset: const Offset(0, -28),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.warmWhite,
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(32)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 24,
                      offset: const Offset(0, -6),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                  child: Form(
                    key: _formKey,
                    child: AutofillGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Create your account',
                              style: theme.textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 6),
                          Text(
                            'Create a new account for a better experience',
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(color: AppColors.textMid),
                          ),
                          const SizedBox(height: 24),

                          Text('I am a...', style: theme.textTheme.titleSmall),
                          const SizedBox(height: 12),
                          UserTypeSelector(
                            selected:  _userType,
                            onChanged: isLoading
                                ? (_) {}
                                : (v) => setState(() => _userType = v),
                          ),
                          const SizedBox(height: 24),

                          ValidationErrorBanner(errors: _validationErrors),

                          Row(
                            children: [
                              Expanded(
                                child: AuthTextField(
                                  label:         'First name',
                                  controller:    _firstNameCtrl,
                                  prefixIcon:    Ionicons.person_circle_outline,
                                  autofillHints: const [AutofillHints.givenName],
                                  enabled:       !isLoading,
                                  validator:     (v) => Validators.required(
                                      v, fieldName: 'First name'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: AuthTextField(
                                  label:         'Last name',
                                  controller:    _lastNameCtrl,
                                  autofillHints: const [AutofillHints.familyName],
                                  enabled:       !isLoading,
                                  validator:     (v) => Validators.required(
                                      v, fieldName: 'Last name'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          AuthTextField(
                            label:         'Email',
                            controller:    _emailCtrl,
                            keyboardType:  TextInputType.emailAddress,
                            prefixIcon:    Ionicons.mail_open_outline,
                            autofillHints: const [AutofillHints.email],
                            enabled:       !isLoading,
                            validator:     Validators.email,
                          ),
                          const SizedBox(height: 16),

                          AuthTextField(
                            label:         'Phone number',
                            controller:    _phoneCtrl,
                            keyboardType:  TextInputType.phone,
                            prefixIcon:    Ionicons.call_outline,
                            hint:          '07XX XXX XXX',
                            autofillHints: const [AutofillHints.telephoneNumber],
                            enabled:       !isLoading,
                            validator:     Validators.phone,
                          ),
                          const SizedBox(height: 16),

                          PasswordField(
                            label:          'Password',
                            controller:     _passwordCtrl,
                            autofillHints:  const [AutofillHints.newPassword],
                            textInputAction: TextInputAction.next,
                            enabled:        !isLoading,
                            validator:      Validators.password,
                          ),
                          const SizedBox(height: 16),

                          PasswordField(
                            label:          'Confirm password',
                            controller:     _confirmCtrl,
                            autofillHints:  const [AutofillHints.newPassword],
                            textInputAction: TextInputAction.done,
                            enabled:        !isLoading,
                            onFieldSubmitted: (_) => _submit(),
                            validator: (v) => Validators.confirmPassword(
                              v, _passwordCtrl.text,
                            ),
                          ),
                          const SizedBox(height: 8),

                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              'By creating an account you agree to our Terms of Service and Privacy Policy.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.textMid,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),

                          AuthButton(
                            label:     'Sign up',
                            onPressed: _submit,
                            isLoading: isLoading,
                          ),
                          const SizedBox(height: 24),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('Already have an account? ',
                                  style: theme.textTheme.bodyMedium),
                              TextButton(
                                onPressed: isLoading ? null : () => context.pop(),
                                child: const Text('Sign in'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RegisterHeader extends StatelessWidget {
  const _RegisterHeader({required this.isLoading});
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, topPadding + 12, 20, 44),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: isLoading ? null : () => context.pop(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.2),
              ),
              child: const Icon(Ionicons.arrow_back_outline,
                  color: Colors.white, size: 20),
            ),
          ),
          Expanded(
            child: Text(
              'Join Beauty Marketplace',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          const SizedBox(width: 40),
        ],
      ),
    );
  }
}