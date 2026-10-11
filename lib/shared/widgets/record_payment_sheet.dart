import 'package:flutter/material.dart';

/// What the business entered when recording a payment.
class PaymentInput {
  const PaymentInput({required this.method, this.amount, this.reference});

  final String method; // cash | mpesa | bank_transfer | other
  final double? amount;
  final String? reference;
}

Future<PaymentInput?> showRecordPaymentSheet(
  BuildContext context, {
  required String title,
  required double expectedAmount,
}) {
  return showModalBottomSheet<PaymentInput>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _RecordPaymentSheet(title: title, expectedAmount: expectedAmount),
  );
}

class _RecordPaymentSheet extends StatefulWidget {
  const _RecordPaymentSheet({required this.title, required this.expectedAmount});

  final String title;
  final double expectedAmount;

  @override
  State<_RecordPaymentSheet> createState() => _RecordPaymentSheetState();
}

class _RecordPaymentSheetState extends State<_RecordPaymentSheet> {
  static const _methods = <(String, String)>[
    ('cash', 'Cash'),
    ('mpesa', 'M-Pesa'),
    ('bank_transfer', 'Bank transfer'),
    ('other', 'Other'),
  ];

  final _formKey = GlobalKey<FormState>();
  late final _amountCtrl =
      TextEditingController(text: widget.expectedAmount.toStringAsFixed(0));
  final _refCtrl = TextEditingController();
  String _method = 'cash';

  @override
  void dispose() {
    _amountCtrl.dispose();
    _refCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ref = _refCtrl.text.trim();
    Navigator.pop(
      context,
      PaymentInput(
        method: _method,
        amount: double.tryParse(_amountCtrl.text.trim()),
        reference: ref.isEmpty ? null : ref,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Record payment',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(widget.title,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline,
                        size: 18, color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Only record this once you have actually received the money. '
                        'Customers pay you directly — this just keeps your revenue figures accurate.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text('How did they pay?', style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final m in _methods)
                    ChoiceChip(
                      label: Text(m.$2),
                      selected: _method == m.$1,
                      onSelected: (_) => setState(() => _method = m.$1),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'Amount received', prefixText: 'KSh '),
                validator: (v) {
                  final n = double.tryParse((v ?? '').trim());
                  if (n == null || n <= 0) return 'Enter the amount received';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _refCtrl,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: _method == 'mpesa'
                      ? 'M-Pesa code (optional)'
                      : 'Reference (optional)',
                  hintText: _method == 'mpesa' ? 'e.g. SHK4X7ABCD' : null,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                    onPressed: _submit, child: const Text('Mark as paid')),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}