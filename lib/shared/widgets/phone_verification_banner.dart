import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons_plus/ionicons_plus.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';


class PhoneVerificationBanner extends ConsumerStatefulWidget {
  const PhoneVerificationBanner({super.key});

  @override
  ConsumerState<PhoneVerificationBanner> createState() =>
      _PhoneVerificationBannerState();
}

class _PhoneVerificationBannerState
    extends ConsumerState<PhoneVerificationBanner> {
  bool _dismissed = false;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);

    if (_dismissed ||
        user == null ||
        user.isPhoneVerified ||
        user.phone == null ||
        user.phone!.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.peach.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.14)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(Icons.sms_rounded, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Verify your phone',
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  "We'll use this to send you booking updates.",
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: AppColors.textMid),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () => context.push(
                    '${AppRoutes.verifyOtp}?phone=${Uri.encodeComponent(user.phone!)}',
                  ),
                  child: Text(
                    'Verify now',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.secondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => _dismissed = true),
            child: const Padding(
              padding: EdgeInsets.only(left: 8),
              child: Icon(Ionicons.close_circle_outline,
                  size: 18, color: AppColors.textMid),
            ),
          ),
        ],
      ),
    );
  }
}