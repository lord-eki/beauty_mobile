import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/dashboard_providers.dart';
import '../widgets/dashboard_error_widget.dart';
import '../../../appointments/presentation/providers/appointment_providers.dart';
import '../../../appointments/presentation/widgets/appointment_widgets.dart';
import '../../../appointments/domain/entities/appointment.dart';
import '../../../../core/router/app_router.dart';

class DashboardAppointmentsScreen extends ConsumerWidget {
  const DashboardAppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appointments = ref.watch(businessAppointmentsProvider);
    final theme        = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Appointments')),
      body: appointments.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => DashboardErrorWidget(
          error:   err,
          onRetry: () => ref
              .read(businessAppointmentsProvider.notifier)
              .refresh(),
          onSubscribe: () => context.push('/profile'),
        ),
        data: (list) {
          if (list.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.calendar_month_outlined,
                      size: 64,
                      color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(height: 16),
                  Text('No appointments yet',
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(
                    'When customers book your services\nthey will appear here.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            );
          }

          // Group by date
          final today    = DateTime.now();
          final upcoming = list.where((a) => a.isUpcoming).toList()
            ..sort((a, b) => a.appointmentDate.compareTo(b.appointmentDate));
          final past = list.where((a) => !a.isUpcoming).toList()
            ..sort((a, b) => b.appointmentDate.compareTo(a.appointmentDate));

          return RefreshIndicator(
            onRefresh: () =>
                ref.read(businessAppointmentsProvider.notifier).refresh(),
            child: ListView(
              children: [
                if (upcoming.isNotEmpty) ...[
                  _Header('Upcoming (${upcoming.length})'),
                  ...upcoming.map((a) => _BusinessAppointmentCard(
                    appointment: a,
                    onStatusChanged: (status) => ref
                        .read(businessAppointmentsProvider.notifier)
                        .updateStatus(
                      appointmentId: a.id,
                      status:        status,
                    ),
                  )),
                ],
                if (past.isNotEmpty) ...[
                  _Header('Past'),
                  ...past.map((a) => _BusinessAppointmentCard(
                    appointment: a,
                    onStatusChanged: null,
                  )),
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

class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
    child: Text(text,
        style: Theme.of(context)
            .textTheme
            .titleSmall
            ?.copyWith(fontWeight: FontWeight.w600)),
  );
}

class _BusinessAppointmentCard extends StatelessWidget {
  const _BusinessAppointmentCard({
    required this.appointment,
    required this.onStatusChanged,
  });

  final Appointment appointment;
  final Future<dynamic> Function(AppointmentStatus)? onStatusChanged;

  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(
                child: Text(appointment.serviceName,
                    style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600)),
              ),
              StatusBadge(status: appointment.status),
            ]),
            const SizedBox(height: 6),
            Row(children: [
              Icon(Icons.calendar_today_outlined,
                  size: 13, color: scheme.onSurfaceVariant),
              const SizedBox(width: 5),
              Text(appointment.displayDateTime,
                  style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant)),
            ]),
            if (appointment.staffName != null) ...[
              const SizedBox(height: 4),
              Row(children: [
                Icon(Icons.person_outline,
                    size: 13, color: scheme.onSurfaceVariant),
                const SizedBox(width: 5),
                Text(appointment.staffName!,
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant)),
              ]),
            ],

            // ── Status action buttons (for upcoming only) ─────────────
            if (onStatusChanged != null &&
                appointment.status == AppointmentStatus.pending) ...[
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => onStatusChanged!(
                        AppointmentStatus.confirmed),
                    child: const Text('Confirm'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => onStatusChanged!(
                        AppointmentStatus.cancelled),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: scheme.error,
                      side: BorderSide(color: scheme.error),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
              ]),
            ],
            if (onStatusChanged != null &&
                appointment.status == AppointmentStatus.confirmed) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () =>
                      onStatusChanged!(AppointmentStatus.completed),
                  child: const Text('Mark as completed'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}