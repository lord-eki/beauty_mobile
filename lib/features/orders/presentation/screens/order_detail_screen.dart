import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons_plus/ionicons_plus.dart';
import '../providers/order_providers.dart';
import '../../domain/entities/order.dart';
import '../../../../core/errors/failures.dart';

class OrderDetailScreen extends ConsumerWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(orderDetailProvider(orderId));
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text('Order #$orderId')),
      body: order.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Ionicons.alert_circle_outline, size: 48, color: scheme.onSurfaceVariant),
              const SizedBox(height: 12),
              Text(
                err is Failure ? err.message : err.toString(),
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () =>
                    ref.read(orderDetailProvider(orderId).notifier).retry(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (o) => RefreshIndicator(
          onRefresh: () =>
              ref.read(orderDetailProvider(orderId).notifier).retry(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('#${o.orderNumber}',
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  Chip(
                    label: Text(o.status.label),
                    backgroundColor: scheme.primaryContainer,
                    side: BorderSide.none,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(o.businessName,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant)),
              const SizedBox(height: 8),
              Row(children: [
                Icon(Ionicons.rocket_outline,
                    size: 16, color: scheme.onSurfaceVariant),
                const SizedBox(width: 6),
                Text(
                  o.deliveryType == DeliveryType.delivery
                      ? 'Delivery'
                      : 'Pickup',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                if (o.paymentReference != null) ...[
                  const SizedBox(width: 12),
                  Icon(Ionicons.reader_outline,
                      size: 16, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 6),
                  Text(o.paymentReference!,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant)),
                ],
              ]),
              const SizedBox(height: 8),
              Row(children: [
                Icon(Ionicons.cash_outline,
                    size: 16, color: scheme.onSurfaceVariant),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    o.isPaid
                        ? 'Paid · ${paymentMethodLabel(o.paymentMethod)}'
                        : 'Pay the seller when you receive your order',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: o.isPaid
                          ? Colors.green.shade700
                          : scheme.onSurfaceVariant,
                      fontWeight: o.isPaid ? FontWeight.w600 : null,
                    ),
                  ),
                ),
              ]),
              const Divider(height: 32),

              Text('Items',
                  style:
                  theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              ...o.items.map((item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('${item.quantity}× ${item.productName}'),
                    ),
                    Text('KSh ${item.totalPrice.toStringAsFixed(0)}'),
                  ],
                ),
              )),

              const Divider(height: 32),
              _SummaryRow(label: 'Subtotal', value: o.subtotal),
              if (o.discountAmount > 0)
                _SummaryRow(label: 'Discount', value: -o.discountAmount),
              if (o.taxAmount > 0) _SummaryRow(label: 'Tax', value: o.taxAmount),
              if (o.deliveryFee > 0)
                _SummaryRow(label: 'Delivery fee', value: o.deliveryFee),
              const SizedBox(height: 4),
              _SummaryRow(
                label: 'Total',
                value: o.totalAmount,
                emphasized: true,
              ),

              if (o.notes != null && o.notes!.isNotEmpty) ...[
                const Divider(height: 32),
                Text('Notes',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(o.notes!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final double value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final style = emphasized
        ? Theme.of(context)
        .textTheme
        .titleMedium
        ?.copyWith(fontWeight: FontWeight.w700)
        : Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text('KSh ${value.toStringAsFixed(0)}', style: style),
        ],
      ),
    );
  }
}