import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons_plus/ionicons_plus.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../../core/router/app_router.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final isProvider = ref.watch(isProviderUserProvider);
    final theme = Theme.of(context);

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CircleAvatar(
            radius: 40,
            backgroundImage: user.profileImage != null
                ? NetworkImage(user.profileImage!)
                : null,
            child: user.profileImage == null
                ? Text(
                    user.firstName.isNotEmpty ? user.firstName[0] : '?',
                    style: const TextStyle(fontSize: 28),
                  )
                : null,
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              user.fullName,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Center(
            child: Text(
              user.email,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          if (user.phone != null)
            Center(
              child: Text(
                user.phone!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          const SizedBox(height: 24),
          ListTile(
            leading: const Icon(Ionicons.create_outline),
            title: const Text('Edit profile'),
            trailing: const Icon(Ionicons.chevron_forward_circle_outline),
            onTap: () => context.push(AppRoutes.editProfile),
          ),
          if (isProvider)
            ListTile(
              leading: const Icon(Ionicons.ribbon_outline),
              title: const Text('Subscription'),
              trailing: const Icon(Ionicons.chevron_forward_circle_outline),
              onTap: () => context.push(AppRoutes.subscription),
            ),
          if (!isProvider)
            ListTile(
              leading: const Icon(Ionicons.receipt_outline),
              title: const Text('Orders'),
              trailing: const Icon(Ionicons.chevron_forward_circle_outline),
              onTap: () => context.push(AppRoutes.orders),
            ),
          const Divider(height: 32),
          ListTile(
            leading: const Icon(Ionicons.log_out_outline, color: Colors.red),
            title: const Text('Log out', style: TextStyle(color: Colors.red)),
            onTap: () => ref.read(authNotifierProvider.notifier).logout(),
          ),
        ],
      ),
    );
  }
}
