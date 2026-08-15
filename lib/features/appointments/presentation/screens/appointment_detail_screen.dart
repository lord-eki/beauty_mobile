import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/appointment_providers.dart';
import '../../domain/entities/appointment.dart';


class AppointmentDetailScreen extends ConsumerWidget {
  const AppointmentDetailScreen({super.key, required this.appointmentId});

  final String appointmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mine = ref.watch(myAppointmentsProvider);
    final business = ref.watch(businessAppointmentsProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    Appointment? appointment;
    bool isBusinessView = false;
    for (final a in mine.value ?? const <Appointment>[]) {
      if (a.id == appointmentId) appointment = a;
    }
    if (appointment == null) {
      for (final a in business.value ?? const <Appointment>[]) {
        if (a.id == appointmentId) {
          appointment = a;
          isBusinessView = true;
        }
      }
    }

    if (appointment == null) {
      if (mine.isLoading || business.isLoading) {
        return Scaffold(
          appBar: AppBar(title: const Text('Appointment')),
          body: const Center(child: CircularProgressIndicator()),
        );
      }
      return Scaffold(
        appBar: AppBar(title: const Text('Appointment')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 48, color: scheme.onSurfaceVariant),
              const SizedBox(height: 12),
              const Text('Appointment not found'),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () {
                  ref.read(myAppointmentsProvider.notifier).refresh();
                  ref.read(businessAppointmentsProvider.notifier).refresh();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final a = appointment;

    return Scaffold(
      appBar: AppBar(title: Text(a.serviceName)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(a.serviceName,
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700)),
              ),
              Chip(
                label: Text(a.status.label),
                backgroundColor: scheme.primaryContainer,
                side: BorderSide.none,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(isBusinessView ? 'Customer booking' : a.businessName,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 16),

          _InfoRow(icon: Icons.calendar_today_outlined, text: a.displayDateTime),
          _InfoRow(
            icon: Icons.schedule_outlined,
            text: '${a.startTime} – ${a.endTime}',
          ),
          if (a.staffName != null)
            _InfoRow(icon: Icons.person_outline, text: a.staffName!),
          if (a.totalAmount != null)
            _InfoRow(
              icon: Icons.payments_outlined,
              text: 'KSh ${a.totalAmount!.toStringAsFixed(0)} · '
                  '${a.paymentStatus.name}',
            ),

          if (a.customerNotes != null && a.customerNotes!.isNotEmpty) ...[
            const Divider(height: 32),
            Text('Notes',
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(a.customerNotes!),
          ],

          if (a.cancellationReason != null) ...[
            const Divider(height: 32),
            Text('Cancellation reason',
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(a.cancellationReason!),
          ],

          if (!isBusinessView && a.status.canCancel) ...[
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => _showCancelDialog(context, ref, a),
                style: OutlinedButton.styleFrom(foregroundColor: scheme.error),
                child: const Text('Cancel appointment'),
              ),
            ),
          ],

          if (isBusinessView && a.status.isActive) ...[
            const SizedBox(height: 32),
            Row(
              children: [
                if (a.status == AppointmentStatus.pending)
                  Expanded(
                    child: FilledButton(
                      onPressed: () => ref
                          .read(businessAppointmentsProvider.notifier)
                          .updateStatus(
                        appointmentId: a.id,
                        status: AppointmentStatus.confirmed,
                      ),
                      child: const Text('Confirm'),
                    ),
                  ),
                if (a.status == AppointmentStatus.confirmed)
                  Expanded(
                    child: FilledButton(
                      onPressed: () => ref
                          .read(businessAppointmentsProvider.notifier)
                          .updateStatus(
                        appointmentId: a.id,
                        status: AppointmentStatus.completed,
                      ),
                      child: const Text('Mark completed'),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showCancelDialog(
      BuildContext context,
      WidgetRef ref,
      Appointment appointment,
      ) {
    final reasonCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel appointment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Are you sure you want to cancel your appointment for '
                '${appointment.serviceName}?'),
            const SizedBox(height: 16),
            TextField(
              controller: reasonCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Reason (optional)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Keep it'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              final failure =
              await ref.read(myAppointmentsProvider.notifier).cancel(
                appointmentId: appointment.id,
                reason: reasonCtrl.text.trim().isEmpty
                    ? null
                    : reasonCtrl.text.trim(),
              );
              if (failure != null && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(failure.message),
                    backgroundColor: Theme.of(context).colorScheme.error,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              } else if (context.mounted) {
                Navigator.of(context).pop();
              }
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Cancel appointment'),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: scheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Text(text),
        ],
      ),
    );
  }
}