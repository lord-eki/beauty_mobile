import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons_plus/ionicons_plus.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_widgets.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/router/app_router.dart';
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
    final authState  = ref.watch(authNotifierProvider);
    final isLoading  = authState is AuthLoading;
    final theme      = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Form(
            key: _formKey,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),


                  Text('Welcome back', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text(
                    'Sign in to continue',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 40),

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
                    autofillHints:   [AutofillHints.password],
                    onFieldSubmitted: (_) => _submit(),
                    validator: (v) => Validators.required(v, fieldName: 'Password'),
                  ),
                  const SizedBox(height: 12),

                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: isLoading ? null : () => context.push(AppRoutes.resetPwd),
                      child: const Text('Forgot password?'),
                    ),
                  ),
                  const SizedBox(height: 24),

                  AuthButton(
                    label:     'Sign in',
                    onPressed: _submit,
                    isLoading: isLoading,
                  ),
                  const SizedBox(height: 32),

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
                            : () => context.push(AppRoutes.register),
                        child: const Text('Sign up'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}