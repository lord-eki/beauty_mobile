import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons_plus/ionicons_plus.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_widgets.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/router/auth_navigation.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/validators.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey    = GlobalKey<FormState>();
  final _emailCtrl  = TextEditingController();
  final _passwordCtrl = TextEditingController();

  Map<String, List<String>> _validationErrors = {};

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _validationErrors = {});
    if (!(_formKey.currentState?.validate() ?? false)) return;

    await ref.read(authNotifierProvider.notifier).login(
      email:    _emailCtrl.text.trim(),
      password: _passwordCtrl.text,
    );

    if (!mounted) return;
    final state = ref.read(authNotifierProvider);

    if (state is AuthError) {
      final failure = state.failure;
      if (failure is ValidationFailure) {
        setState(() => _validationErrors = failure.errors);
      } else {
        _showErrorSnackBar(failure.message);
        ref.read(authNotifierProvider.notifier).clearError();
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
  
    ref.listen<AuthState>(authNotifierProvider, (prev, next) {
      if (next is AuthAuthenticated && prev is! AuthAuthenticated) {
        handleAuthSuccess(context, next.user);
      }
    });

    final authState  = ref.watch(authNotifierProvider);
    final isLoading  = authState is AuthLoading;
    final theme      = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.warmWhite,
      body: Column(
        children: [
          _AuthHeader(
            title: 'Beauty Marketplace',
            subtitle: 'Your beauty, booked simply',
          ),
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
                  padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
                  child: Form(
                    key: _formKey,
                    child: AutofillGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Welcome back',
                              style: theme.textTheme.headlineMedium
                                  ?.copyWith(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 8),
                          Text(
                            'Sign in to enjoy the best beauty experience',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.textMid,
                            ),
                          ),
                          const SizedBox(height: 32),

                          ValidationErrorBanner(errors: _validationErrors),

                          AuthTextField(
                            label:          'Email',
                            controller:     _emailCtrl,
                            keyboardType:   TextInputType.emailAddress,
                            prefixIcon:     Ionicons.mail_open_outline,
                            autofillHints:  const [AutofillHints.email],
                            textInputAction: TextInputAction.next,
                            enabled:        !isLoading,
                            validator:      Validators.email,
                          ),
                          const SizedBox(height: 16),

                          PasswordField(
                            label:          'Password',
                            controller:     _passwordCtrl,
                            enabled:        !isLoading,
                            textInputAction: TextInputAction.done,
                            autofillHints:   const [AutofillHints.password],
                            onFieldSubmitted: (_) => _submit(),
                            validator: (v) =>
                                Validators.required(v, fieldName: 'Password'),
                          ),
                          const SizedBox(height: 8),

                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: isLoading
                                  ? null
                                  : () => context.push(AppRoutes.forgotPassword),
                              child: const Text('Forgot password?'),
                            ),
                          ),
                          const SizedBox(height: 16),

                          AuthButton(
                            label:     'Log in',
                            onPressed: _submit,
                            isLoading: isLoading,
                          ),
                          const SizedBox(height: 28),

                          const OrDivider(label: 'Or login with'),
                          const SizedBox(height: 20),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _SocialButton(icon: Ionicons.logo_google),
                              const SizedBox(width: 16),
                              _SocialButton(icon: Ionicons.logo_apple),
                              const SizedBox(width: 16),
                              _SocialButton(icon: Ionicons.logo_facebook),
                            ],
                          ),
                          const SizedBox(height: 28),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Don't have an account? ",
                                style: theme.textTheme.bodyMedium,
                              ),
                              TextButton(
                                onPressed: isLoading
                                    ? null
                                    : () {
                                        // Keep the "where to return" hint alive
                                        final from = GoRouterState.of(context)
                                            .uri
                                            .queryParameters['from'];
                                        context.push(
                                          from == null
                                              ? AppRoutes.register
                                              : '${AppRoutes.register}?from=${Uri.encodeComponent(from)}',
                                        );
                                      },
                                child: const Text('Sign up'),
                              ),
                            ],
                          ),
                          TextButton(
                            onPressed:
                                isLoading ? null : () => context.go(AppRoutes.home),
                            child: const Text('Continue browsing'),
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

class _AuthHeader extends StatelessWidget {
  const _AuthHeader({required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(24, topPadding + 28, 24, 64),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(Icons.spa_rounded,
                size: 30, color: AppColors.primary),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.85),
                ),
          ),
        ],
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.icon});
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.lavender.withValues(alpha: 0.45),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.1),
        ),
      ),
      child: Icon(icon, color: AppColors.textDark, size: 22),
    );
  }
}