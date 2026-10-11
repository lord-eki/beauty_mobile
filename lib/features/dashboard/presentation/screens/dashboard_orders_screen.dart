import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons_plus/ionicons_plus.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/external_links.dart';
import '../../../../shared/widgets/record_payment_sheet.dart';
import '../../../discoveries/presentation/widgets/discovery_widgets.dart';
import '../../../orders/domain/entities/order.dart';
import '../../../orders/presentation/providers/order_providers.dart';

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
        error: (err, _) => ErrorRetryWidget(
          message: err is Failure ? err.message : err.toString(),
          onRetry: () => ref.read(businessOrdersProvider.notifier).refresh(),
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
            onRefresh: () => ref.read(businessOrdersProvider.notifier).refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _OrderCard(order: list[i]),
            ),
          );
        },
      ),
    );
  }
}

class _OrderCard extends ConsumerStatefulWidget {
  const _OrderCard({required this.order});

  final Order order;

  @override
  ConsumerState<_OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends ConsumerState<_OrderCard> {
  bool _busy = false;

  Future<void> _run(Future<Failure?> Function() action, {String? success}) async {
    setState(() => _busy = true);
    final failure = await action();
    if (!mounted) return;
    setState(() => _busy = false);
    final messenger = ScaffoldMessenger.of(context);
    if (failure != null) {
      messenger.showSnackBar(SnackBar(
        content: Text(failure.message),
        backgroundColor: Theme.of(context).colorScheme.error,
        duration: const Duration(seconds: 6),
      ));
    } else if (success != null) {
      messenger.showSnackBar(SnackBar(content: Text(success)));
    }
  }

  void _setStatus(String status, String message) => _run(
        () => ref
            .read(businessOrdersProvider.notifier)
            .updateStatus(widget.order.id, status),
        success: message,
      );

  Future<void> _recordPayment() async {
    final o = widget.order;
    final input = await showRecordPaymentSheet(
      context,
      title: 'Order #${o.orderNumber}',
      expectedAmount: o.totalAmount,
    );
    if (input == null || !mounted) return;
    await _run(
      () => ref.read(businessOrdersProvider.notifier).recordPayment(
            o.id,
            method: input.method,
            amount: input.amount,
            reference: input.reference,
          ),
      success: 'Payment recorded',
    );
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.order;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDelivery = o.deliveryType == DeliveryType.delivery;
    final address = o.deliveryAddress?['address'] as String?;
    final phone = (o.deliveryAddress?['phone'] as String?) ?? o.customerPhone;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(children: [
              Expanded(
                child: Text('#${o.orderNumber}',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
              ),
              _Chip(label: o.status.label, color: _statusColor(o.status, scheme)),
              const SizedBox(width: 6),
              _Chip(
                label: o.isPaid ? 'Paid' : 'Unpaid',
                color: o.isPaid ? Colors.green.shade700 : Colors.orange.shade800,
              ),
            ]),
            const SizedBox(height: 8),

            // Customer
            if (o.customerName != null && o.customerName!.isNotEmpty)
              Row(children: [
                Icon(Ionicons.person_outline,
                    size: 15, color: scheme.onSurfaceVariant),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(o.customerName!,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600)),
                ),
                if (phone != null && phone.isNotEmpty) ...[
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Call',
                    icon: const Icon(Ionicons.call_outline, size: 20),
                    onPressed: () => ExternalLinks.call(context, phone),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'WhatsApp',
                    icon: const Icon(Ionicons.logo_whatsapp, size: 20),
                    onPressed: () => ExternalLinks.whatsApp(context, phone,
                        message: 'Hi, about your order #${o.orderNumber}'),
                  ),
                ],
              ]),

            // Items
            const SizedBox(height: 4),
            ...o.items.map((it) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(children: [
                    Expanded(
                        child: Text('${it.quantity}× ${it.productName}',
                            style: theme.textTheme.bodySmall)),
                    Text('KSh ${it.totalPrice.toStringAsFixed(0)}',
                        style: theme.textTheme.bodySmall),
                  ]),
                )),
            const Divider(height: 18),

            // Delivery + total
            Row(children: [
              Icon(isDelivery ? Ionicons.bicycle_outline : Ionicons.walk_outline,
                  size: 15, color: scheme.onSurfaceVariant),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  isDelivery ? (address ?? 'Delivery') : 'Customer pickup',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
              Text('KSh ${o.totalAmount.toStringAsFixed(0)}',
                  style: theme.textTheme.titleSmall?.copyWith(
                      color: scheme.primary, fontWeight: FontWeight.w800)),
            ]),
            if (o.notes != null && o.notes!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text('Note: ${o.notes}', style: theme.textTheme.bodySmall),
            ],

            // Paid details
            if (o.isPaid) ...[
              const SizedBox(height: 8),
              Row(children: [
                Icon(Icons.check_circle,
                    size: 16, color: Colors.green.shade700),
                const SizedBox(width: 6),
                Text(
                  'Paid · ${paymentMethodLabel(o.paymentMethod)}'
                  '${o.paymentReference != null ? ' · ${o.paymentReference}' : ''}',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: Colors.green.shade700),
                ),
              ]),
            ],

            // Actions
            ..._actions(o, scheme),
          ],
        ),
      ),
    );
  }

  List<Widget> _actions(Order o, ColorScheme scheme) {
    if (_busy) {
      return const [
        SizedBox(height: 12),
        Center(child: SizedBox(
            height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2))),
      ];
    }

    final isDelivery = o.deliveryType == DeliveryType.delivery;
    Widget cancel(String label) => OutlinedButton(
          onPressed: () => _setStatus('cancelled', 'Order cancelled'),
          style: OutlinedButton.styleFrom(
            foregroundColor: scheme.error,
            side: BorderSide(color: scheme.error),
          ),
          child: Text(label),
        );

    switch (o.status) {
      case OrderStatus.pending:
        return [
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: FilledButton(
                onPressed: () => _setStatus('confirmed', 'Order confirmed'),
                child: const Text('Confirm order'),
              ),
            ),
            const SizedBox(width: 10),
            cancel('Decline'),
          ]),
        ];

      case OrderStatus.confirmed:
      case OrderStatus.processing:
        return [
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: FilledButton(
                onPressed: () => _setStatus(
                  'shipped',
                  isDelivery ? 'Marked as out for delivery' : 'Marked as ready for pickup',
                ),
                child: Text(isDelivery ? 'Out for delivery' : 'Ready for pickup'),
              ),
            ),
            const SizedBox(width: 10),
            cancel('Cancel'),
          ]),
        ];

      case OrderStatus.shipped:
        return [
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => _setStatus(
                'delivered',
                isDelivery ? 'Marked as delivered' : 'Marked as handed over',
              ),
              child: Text(isDelivery ? 'Mark as delivered' : 'Mark as handed over'),
            ),
          ),
        ];

      case OrderStatus.delivered:
        if (o.isPaid) return const [];
        return [
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _recordPayment,
              icon: const Icon(Ionicons.cash_outline, size: 18),
              label: const Text('Record payment received'),
            ),
          ),
        ];

      default:
        return const [];
    }
  }

  Color _statusColor(OrderStatus s, ColorScheme scheme) => switch (s) {
        OrderStatus.pending => Colors.orange.shade800,
        OrderStatus.confirmed || OrderStatus.processing => scheme.primary,
        OrderStatus.shipped => Colors.blue.shade700,
        OrderStatus.delivered => Colors.green.shade700,
        _ => scheme.error,
      };
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(label,
            style: TextStyle(
                color: color, fontSize: 11, fontWeight: FontWeight.w700)),
      );
}