import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons_plus/ionicons_plus.dart';
import '../../../dashboard/presentation/providers/dashboard_providers.dart';
import '../../../../core/errors/failures.dart';

class SubscriptionScreen extends ConsumerStatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  ConsumerState<SubscriptionScreen> createState() =>
      _SubscriptionScreenState();
}

class _SubscriptionScreenState extends ConsumerState<SubscriptionScreen> {
  final _phoneCtrl = TextEditingController();
  bool _paying = false;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(myBusinessProfileProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Subscription')),
      body: profile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Text(err is Failure ? err.message : err.toString()),
        ),
        data: (p) {
          final active = p.hasActiveSubscription;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            active ? Ionicons.checkmark_circle_outline : Ionicons.alert_circle_outline,
                            color: active ? Colors.green : scheme.error,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            active ? 'Active' : (p.subscriptionStatus ?? 'None'),
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      if (p.subscriptionEndDate != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          active
                              ? 'Renews / expires on '
                              '${p.subscriptionEndDate!.toLocal().toString().split(' ').first}'
                              : 'Expired on '
                              '${p.subscriptionEndDate!.toLocal().toString().split(' ').first}',
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                      if (p.isSubscriptionExpiringSoon) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Your subscription is expiring soon — renew below to '
                              'avoid interruption.',
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: scheme.error),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text('Pay via M-Pesa',
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'M-Pesa phone number',
                  hintText: '07XXXXXXXX',
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _paying ? null : _pay,
                  child: _paying
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                      : const Text('Pay subscription'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _pay() async {
    final phone = _phoneCtrl.text.trim();
    if (phone.isEmpty) return;

    setState(() => _paying = true);
    final result =
    await ref.read(paySubscriptionUseCaseProvider).call(phone: phone);
    setState(() => _paying = false);

    if (!mounted) return;

    if (result.failure != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.failure!.message),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('STK push sent — check your phone to complete payment.'),
      ),
    );
    ref.invalidate(myBusinessProfileProvider);
  }
}