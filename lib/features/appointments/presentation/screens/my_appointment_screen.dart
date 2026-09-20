import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/appointment_providers.dart';
import '../widgets/appointment_widgets.dart';
import '../../domain/entities/appointment.dart';
import 'package:ionicons_plus/ionicons_plus.dart';

class MyAppointmentsScreen extends ConsumerWidget {
  const MyAppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appointments = ref.watch(myAppointmentsProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('My Appointments')),
      body: appointments.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                size: 48,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                err.toString(),
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () =>
                    ref.read(myAppointmentsProvider.notifier).refresh(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (list) {
          if (list.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Ionicons.calendar_outline,
                      size: 64,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No appointments yet',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Book a service to get started',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () => context.go('/home'),
                      child: const Text('Explore services'),
                    ),
                  ],
                ),
              ),
            );
          }

          // Split into upcoming and past
          final upcoming = list.where((a) => a.isUpcoming).toList();
          final past = list.where((a) => !a.isUpcoming).toList();

          return RefreshIndicator(
            onRefresh: () =>
                ref.read(myAppointmentsProvider.notifier).refresh(),
            child: ListView(
              children: [
                if (upcoming.isNotEmpty) ...[
                  _SectionHeader(title: 'Upcoming (${upcoming.length})'),
                  ...upcoming.map(
                    (a) => AppointmentCard(
                      appointment: a,
                      onTap: () => context.push('/appointments/${a.id}'),
                      onCancel: () => _showCancelDialog(context, ref, a),
                    ),
                  ),
                ],
                if (past.isNotEmpty) ...[
                  _SectionHeader(title: 'Past'),
                  ...past.map(
                    (a) => AppointmentCard(
                      appointment: a,
                      onTap: () => context.push('/appointments/${a.id}'),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showCancelDialog(
    BuildContext context,
    WidgetRef ref,
    Appointment appointment,
  ) {
    showDialog<void>(
      context: context,
      builder: (ctx) => _CancelDialog(
        appointment: appointment,
        onConfirm: (reason) async {
          Navigator.of(ctx).pop();
          final failure = await ref
              .read(myAppointmentsProvider.notifier)
              .cancel(appointmentId: appointment.id, reason: reason);
          if (failure != null && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(failure.message),
                backgroundColor: Theme.of(context).colorScheme.error,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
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
        style: Theme.of(
          context,
        ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _CancelDialog extends StatefulWidget {
  const _CancelDialog({required this.appointment, required this.onConfirm});
  final Appointment appointment;
  final void Function(String? reason) onConfirm;

  @override
  State<_CancelDialog> createState() => _CancelDialogState();
}

class _CancelDialogState extends State<_CancelDialog> {
  final _reasonCtrl = TextEditingController();

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Cancel appointment'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Are you sure you want to cancel your appointment for '
            '${widget.appointment.serviceName}?',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _reasonCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Reason (optional)',
              hintText: 'Let the business know why...',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Keep it'),
        ),
        TextButton(
          onPressed: () => widget.onConfirm(
            _reasonCtrl.text.trim().isEmpty ? null : _reasonCtrl.text.trim(),
          ),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          child: const Text('Cancel appointment'),
        ),
      ],
    );
  }
}
