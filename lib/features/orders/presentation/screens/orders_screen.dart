import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons_plus/ionicons_plus.dart';
import '../providers/order_providers.dart';
import '../../domain/entities/order.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(myOrdersProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      body: orders.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Ionicons.alert_circle_outline, size: 48, color: scheme.onSurfaceVariant),
              const SizedBox(height: 12),
              Text(err.toString(),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: scheme.onSurfaceVariant)),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => ref.read(myOrdersProvider.notifier).refresh(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (list) {
          if (list.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Ionicons.cart_outline,
                      size: 64, color: scheme.onSurfaceVariant),
                  const SizedBox(height: 16),
                  Text('No orders yet', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text('Products you order will show up here',
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant)),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => context.go('/home'),
                    child: const Text('Explore products'),
                  ),
                ],
              ),
            );
          }

          final active = list.where((o) => o.status.isActive).toList();
          final closed = list.where((o) => !o.status.isActive).toList();

          return RefreshIndicator(
            onRefresh: () => ref.read(myOrdersProvider.notifier).refresh(),
            child: ListView(
              children: [
                if (active.isNotEmpty) ...[
                  _SectionHeader(title: 'Active (${active.length})'),
                  ...active.map((o) => _OrderTile(order: o)),
                ],
                if (closed.isNotEmpty) ...[
                  const _SectionHeader(title: 'Past'),
                  ...closed.map((o) => _OrderTile(order: o)),
                ],
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        title,
        style: Theme.of(context)
            .textTheme
            .titleSmall
            ?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order});
  final Order order;

  Color _statusColor(BuildContext context, OrderStatus status) {
    final scheme = Theme.of(context).colorScheme;
    return switch (status) {
      OrderStatus.delivered => Colors.green,
      OrderStatus.cancelled || OrderStatus.refunded => scheme.error,
      _ => scheme.primary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        title: Text('#${order.orderNumber}',
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Text(
          '${order.businessName} · KSh ${order.totalAmount.toStringAsFixed(0)}',
        ),
        trailing: Chip(
          label: Text(
            order.status.label,
            style: TextStyle(
              fontSize: 11,
              color: _statusColor(context, order.status),
              fontWeight: FontWeight.w600,
            ),
          ),
          backgroundColor:
          _statusColor(context, order.status).withValues(alpha: 0.1),
          side: BorderSide.none,
          padding: EdgeInsets.zero,
        ),
        onTap: () => context.push('/orders/${order.id}'),
      ),
    );
  }
}