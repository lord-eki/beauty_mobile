import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_providers.dart';
import '../widgets/auth_widgets.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/validators.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key, this.token, this.email});

  final String? token;
  final String? email;

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey        = GlobalKey<FormState>();
  final _passwordCtrl   = TextEditingController();
  final _confirmCtrl    = TextEditingController();

  bool _isSubmitting = false;
  Map<String, List<String>> _validationErrors = {};

  bool get _hasValidLink =>
      (widget.token?.isNotEmpty ?? false) && (widget.email?.isNotEmpty ?? false);

  @override
  void dispose() {
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _validationErrors = {});
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);
    final failure = await ref.read(authNotifierProvider.notifier).resetPassword(
      token:       widget.token!,
      email:       widget.email!,
      newPassword: _passwordCtrl.text,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (failure != null) {
      if (failure is ValidationFailure) {
        setState(() => _validationErrors = failure.errors);
      } 
      return;
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Password reset. Please log in with your new password.'),
        backgroundColor: AppColors.secondary,
        behavior: SnackBarBehavior.floating,
      ),
    );
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.warmWhite,
      body: Column(
        children: [
          _Header(),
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
                  child: _hasValidLink
                      ? Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Set a new password',
                                  style: theme.textTheme.headlineMedium
                                      ?.copyWith(fontWeight: FontWeight.w800)),
                              const SizedBox(height: 8),
                              Text(
                                'Resetting the password for ${widget.email}',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textMid,
                                ),
                              ),
                              const SizedBox(height: 28),

                              ValidationErrorBanner(errors: _validationErrors),

                              PasswordField(
                                label:          'New password',
                                controller:     _passwordCtrl,
                                autofillHints:  const [AutofillHints.newPassword],
                                textInputAction: TextInputAction.next,
                                enabled:        !_isSubmitting,
                                validator:      Validators.password,
                              ),
                              const SizedBox(height: 16),

                              PasswordField(
                                label:          'Confirm new password',
                                controller:     _confirmCtrl,
                                autofillHints:  const [AutofillHints.newPassword],
                                textInputAction: TextInputAction.done,
                                enabled:        !_isSubmitting,
                                onFieldSubmitted: (_) => _submit(),
                                validator: (v) => Validators.confirmPassword(
                                  v, _passwordCtrl.text,
                                ),
                              ),
                              const SizedBox(height: 28),

                              AuthButton(
                                label:     'Reset password',
                                onPressed: _submit,
                                isLoading: _isSubmitting,
                              ),
                            ],
                          ),
                        )
                      : _InvalidLink(
                          onRequestNew: () =>
                              context.go(AppRoutes.forgotPassword),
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

class _InvalidLink extends StatelessWidget {
  const _InvalidLink({required this.onRequestNew});
  final VoidCallback onRequestNew;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: AppColors.error.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Icon(Icons.link_off_rounded,
              color: AppColors.error, size: 32),
        ),
        const SizedBox(height: 20),
        Text('Link invalid or expired',
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        Text(
          'This password reset link is no longer valid. Request a new one to continue.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textMid),
        ),
        const SizedBox(height: 28),
        AuthButton(label: 'Request new link', onPressed: onRequestNew),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, topPadding + 28, 20, 44),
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
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(Icons.lock_reset_rounded,
                size: 26, color: AppColors.primary),
          ),
          const SizedBox(height: 12),
          Text(
            'Reset your password',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}