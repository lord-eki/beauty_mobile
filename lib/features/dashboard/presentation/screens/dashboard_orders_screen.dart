import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons_plus/ionicons_plus.dart';
import '../../../orders/presentation/providers/order_providers.dart';
import '../../../orders/domain/entities/order.dart';
import '../../../../core/errors/failures.dart';

class DashboardOrdersScreen extends ConsumerWidget {
  const DashboardOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(businessOrdersProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Business Orders')),
      body: orders.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Ionicons.alert_circle_outline, size: 48, color: scheme.onSurfaceVariant),
              const SizedBox(height: 12),
              Text(err is Failure ? err.message : err.toString()),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () =>
                    ref.read(businessOrdersProvider.notifier).refresh(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (list) {
          if (list.isEmpty) {
            return Center(
              child: Text('No incoming orders yet',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(color: scheme.onSurfaceVariant)),
            );
          }
          return RefreshIndicator(
            onRefresh: () =>
                ref.read(businessOrdersProvider.notifier).refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final o = list[i];
                return Card(
                  child: ListTile(
                    title: Text('#${o.orderNumber}'),
                    subtitle: Text(
                      '${o.items.length} item(s) · KSh ${o.totalAmount.toStringAsFixed(0)}\n'
                          '${o.status.label}',
                    ),
                    isThreeLine: true,
                    trailing: o.status == OrderStatus.confirmed ||
                        o.status == OrderStatus.processing
                        ? FilledButton(
                      onPressed: () async {
                        final failure = await ref
                            .read(businessOrdersProvider.notifier)
                            .fulfill(o.id);
                        if (failure != null && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(failure.message)),
                          );
                        }
                      },
                      child: const Text('Fulfill'),
                    )
                        : null,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}