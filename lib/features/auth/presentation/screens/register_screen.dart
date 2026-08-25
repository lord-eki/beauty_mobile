import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons_plus/ionicons_plus.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_widgets.dart';
import '../../../../core/errors/failures.dart';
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
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState is AuthLoading;
    final theme     = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create account'),
        leading: IconButton(
          icon: const Icon(Ionicons.arrow_back_circle_outline),
          onPressed: isLoading ? null : () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Form(
            key: _formKey,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('I am a...', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  UserTypeSelector(
                    selected:  _userType,
                    onChanged: isLoading
                        ? (_) {}
                        : (v) => setState(() => _userType = v),
                  ),
                  const SizedBox(height: 28),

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
                          validator:     (v) => Validators.required(v, fieldName: 'First name'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AuthTextField(
                          label:         'Last name',
                          controller:    _lastNameCtrl,
                          autofillHints: const [AutofillHints.familyName],
                          enabled:       !isLoading,
                          validator:     (v) => Validators.required(v, fieldName: 'Last name'),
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
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  AuthButton(
                    label:     'Create account',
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
    );
  }
}