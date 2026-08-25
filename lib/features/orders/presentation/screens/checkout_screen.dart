import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons_plus/ionicons_plus.dart';
import '../providers/order_providers.dart';
import '../../domain/entities/order.dart';
import '../../../../core/utils/validators.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _phoneCtrl   = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _notesCtrl   = TextEditingController();
  final _formKey     = GlobalKey<FormState>();

  DeliveryType _deliveryType = DeliveryType.pickup;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    await ref.read(checkoutProvider.notifier).placeOrder(
      deliveryType: _deliveryType,
      deliveryAddress: _deliveryType == DeliveryType.delivery
          ? {'address': _addressCtrl.text.trim()}
          : null,
      notes: _notesCtrl.text.trim().isEmpty
          ? null
          : _notesCtrl.text.trim(),
    );
  }

  Future<void> _pay(String orderId, double amount) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    await ref.read(checkoutProvider.notifier).initiatePayment(
      phone:  _phoneCtrl.text.trim(),
      amount: amount,
    );
  }

  @override
  Widget build(BuildContext context) {
    final checkoutState = ref.watch(checkoutProvider);
    final cart          = ref.watch(cartProvider);
    final cartNotifier  = ref.read(cartProvider.notifier);
    final theme         = Theme.of(context);
    final scheme        = theme.colorScheme;

    // Listen for terminal states
    ref.listen<CheckoutState>(checkoutProvider, (_, next) {
      if (next is CheckoutSuccess) {
        context.go('/orders/${next.order.id}');
        ref.read(checkoutProvider.notifier).reset();
      } else if (next is CheckoutFailed) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.failure.message),
            backgroundColor: scheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
        ref.read(checkoutProvider.notifier).reset();
      }
    });

    final isPlacing  = checkoutState is CheckoutPlacingOrder;
    final isAwaiting = checkoutState is CheckoutAwaitingMpesa;
    final orderId    = isAwaiting
        ? (checkoutState).orderId
        : null;
    final pollCount  = isAwaiting
        ? (checkoutState).pollCount
        : 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Order summary ──────────────────────────────────────────
              Text('Order summary',
                  style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              ...cart.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${item.productName} × ${item.quantity}',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    Text(
                      'KSh ${item.total.toStringAsFixed(0)}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              )),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total',
                      style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700)),
                  Text(
                    'KSh ${cartNotifier.subtotal.toStringAsFixed(0)}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // ── Delivery type ──────────────────────────────────────────
              Text('Delivery',
                  style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              Row(children: [
                _DeliveryOption(
                  label:     'Pickup',
                  icon:      Ionicons.walk_outline,
                  selected:  _deliveryType == DeliveryType.pickup,
                  onTap:     () =>
                      setState(() => _deliveryType = DeliveryType.pickup),
                ),
                const SizedBox(width: 12),
                _DeliveryOption(
                  label:     'Delivery',
                  icon:      Ionicons.bicycle_outline,
                  selected:  _deliveryType == DeliveryType.delivery,
                  onTap:     () =>
                      setState(() => _deliveryType = DeliveryType.delivery),
                ),
              ]),
              if (_deliveryType == DeliveryType.delivery) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _addressCtrl,
                  decoration: const InputDecoration(
                    labelText:  'Delivery address',
                    prefixIcon: Icon(Ionicons.location_outline),
                  ),
                  validator: (v) =>
                      Validators.required(v, fieldName: 'Delivery address'),
                ),
              ],
              const SizedBox(height: 20),

              // ── Notes ──────────────────────────────────────────────────
              TextFormField(
                controller: _notesCtrl,
                maxLines:   2,
                decoration: const InputDecoration(
                  labelText: 'Order notes (optional)',
                  hintText:  'Special instructions...',
                ),
              ),
              const SizedBox(height: 28),

              // ── M-Pesa section ─────────────────────────────────────────
              Text('Payment — M-Pesa',
                  style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(
                'You will receive an STK push on your phone to complete payment.',
                style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller:  _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText:  'M-Pesa phone number',
                  prefixIcon: Icon(Ionicons.phone_portrait_outline),
                  hintText:   '07XX XXX XXX',
                ),
                validator: Validators.phone,
              ),
              const SizedBox(height: 32),

              // ── M-Pesa waiting state ───────────────────────────────────
              if (isAwaiting) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color:        scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text(
                        'Waiting for M-Pesa confirmation...',
                        style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Enter your M-Pesa PIN on your phone to complete payment.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onPrimaryContainer),
                      ),
                      const SizedBox(height: 8),
                      // Show seconds elapsed
                      Text(
                        '${pollCount * 3}s elapsed',
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // ── Action button ──────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: (isPlacing || isAwaiting)
                      ? null
                      : isAwaiting
                      ? null
                      : orderId == null
                      ? _placeOrder
                      : () => _pay(
                    orderId,
                    cartNotifier.subtotal,
                  ),
                  child: (isPlacing || isAwaiting)
                      ? const SizedBox(
                    height: 22, width: 22,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.5, color: Colors.white),
                  )
                      : Text(orderId == null
                      ? 'Place order'
                      : 'Pay KSh ${cartNotifier.subtotal.toStringAsFixed(0)} via M-Pesa'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeliveryOption extends StatelessWidget {
  const _DeliveryOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String    label;
  final IconData  icon;
  final bool      selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color:        selected ? scheme.primaryContainer : scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? scheme.primary : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            children: [
              Icon(icon,
                  color: selected ? scheme.primary : scheme.onSurfaceVariant),
              const SizedBox(height: 6),
              Text(label,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: selected ? scheme.primary : scheme.onSurfaceVariant,
                  )),
            ],
          ),
        ),
      ),
    );
  }
}