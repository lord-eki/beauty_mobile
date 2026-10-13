import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../providers/dashboard_providers.dart';


class ListingQuotaBanner extends ConsumerWidget {
  const ListingQuotaBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(subscriptionInfoProvider).value;
    if (info == null || info.unlimited) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final full = !info.canAdd;
    final color = full ? scheme.error : scheme.primary;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(full ? Icons.lock_outline : Icons.workspace_premium_outlined,
                size: 18, color: color),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                full
                    ? 'Free limit reached'
                    : 'Free plan · ${info.used} of ${info.freeLimit} listings used',
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            TextButton(
              onPressed: () => context.push(AppRoutes.subscription),
              child: const Text('Upgrade'),
            ),
          ]),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: info.freeLimit == 0
                  ? 1
                  : (info.used / info.freeLimit).clamp(0, 1).toDouble(),
              minHeight: 6,
              color: color,
              backgroundColor: color.withValues(alpha: 0.15),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            full
                ? 'Subscribe for KSh ${info.monthlyPrice.toStringAsFixed(0)}/month '
                    'to add unlimited services and products.'
                : 'Services and products share the free allowance. '
                    'Subscribe for KSh ${info.monthlyPrice.toStringAsFixed(0)}/month for unlimited listings.',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Call before opening an "add" form. Returns true when the business may add
/// another listing; otherwise explains the limit and offers to subscribe.
Future<bool> ensureCanAddListing(BuildContext context, WidgetRef ref) async {
  try {
    final info = await ref.read(subscriptionInfoProvider.future);
    if (info.canAdd) return true;

    if (!context.mounted) return false;
    final subscribe = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Free limit reached'),
        content: Text(
          "You've used your ${info.freeLimit} free "
          "${info.freeLimit == 1 ? 'listing' : 'listings'}.\n\n"
          'Subscribe for KSh ${info.monthlyPrice.toStringAsFixed(0)} per month '
          'to add as many services and products as you like.',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Not now')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('View plan')),
        ],
      ),
    );
    if (subscribe == true && context.mounted) {
      context.push(AppRoutes.subscription);
    }
    return false;
  } catch (_) {
    return true;
  }
}