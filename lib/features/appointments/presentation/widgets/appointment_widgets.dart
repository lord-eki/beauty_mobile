import 'package:flutter/material.dart';
import '../../domain/entities/appointment.dart';
import '../../domain/entities/available_slot.dart';

// ── Status badge ──────────────────────────────────────────────────────────────

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});
  final AppointmentStatus status;

  @override
  Widget build(BuildContext context) {
    final (color, bg) = switch (status) {
      AppointmentStatus.confirmed  => (Colors.green[700]!,  Colors.green[50]!),
      AppointmentStatus.pending    => (Colors.orange[700]!, Colors.orange[50]!),
      AppointmentStatus.inProgress => (Colors.blue[700]!,   Colors.blue[50]!),
      AppointmentStatus.completed  => (Colors.grey[700]!,   Colors.grey[100]!),
      AppointmentStatus.cancelled  => (Colors.red[700]!,    Colors.red[50]!),
      AppointmentStatus.noShow     => (Colors.red[900]!,    Colors.red[100]!),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(
        status.label,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }
}

// ── Appointment card ──────────────────────────────────────────────────────────

class AppointmentCard extends StatelessWidget {
  const AppointmentCard({
    super.key,
    required this.appointment,
    required this.onTap,
    this.onCancel,
    this.showBusiness = true,
  });

  final Appointment appointment;
  final VoidCallback onTap;
  final VoidCallback? onCancel;
  final bool showBusiness;

  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap:        onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      appointment.serviceName,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  StatusBadge(status: appointment.status),
                ],
              ),
              if (showBusiness) ...[
                const SizedBox(height: 4),
                Text(
                  appointment.businessName,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              const Divider(height: 1),
              const SizedBox(height: 10),
              Row(children: [
                Icon(Icons.calendar_today_outlined,
                    size: 14, color: scheme.onSurfaceVariant),
                const SizedBox(width: 6),
                Text(
                  appointment.displayDateTime,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (appointment.staffName != null) ...[
                  const SizedBox(width: 16),
                  Icon(Icons.person_outline,
                      size: 14, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text(
                    appointment.staffName!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ]),
              if (appointment.totalAmount != null) ...[
                const SizedBox(height: 6),
                Row(children: [
                  Icon(Icons.payments_outlined,
                      size: 14, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 6),
                  Text(
                    'KSh ${appointment.totalAmount!.toStringAsFixed(0)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ]),
              ],
              if (onCancel != null && appointment.status.canCancel) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: onCancel,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: scheme.error,
                      side: BorderSide(color: scheme.error),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: const Text('Cancel appointment'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── Slot grid ─────────────────────────────────────────────────────────────────

class SlotGrid extends StatelessWidget {
  const SlotGrid({
    super.key,
    required this.slots,
    required this.selectedSlot,
    required this.onSlotTap,
  });

  final List<AvailableSlot> slots;
  final AvailableSlot? selectedSlot;
  final void Function(AvailableSlot) onSlotTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final available = slots.where((s) => s.isAvailable).toList();

    if (available.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.event_busy, size: 48, color: scheme.onSurfaceVariant),
              const SizedBox(height: 12),
              Text(
                'No times available on this day — try another date',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap:  true,
      physics:     const NeverScrollableScrollPhysics(),
      padding:     const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount:   3,
        mainAxisSpacing:  10,
        crossAxisSpacing: 10,
        childAspectRatio: 2.2,
      ),
      itemCount: available.length,
      itemBuilder: (_, i) {
        final slot       = available[i];
        final isSelected = slot == selectedSlot;
        return GestureDetector(
          onTap: () => onSlotTap(slot),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              color: isSelected ? scheme.primary : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(10),
              border: isSelected
                  ? null
                  : Border.all(color: scheme.outlineVariant),
            ),
            alignment: Alignment.center,
            child: Text(
              slot.displayTime,
              style: TextStyle(
                fontSize:   13,
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? scheme.onPrimary
                    : scheme.onSurfaceVariant,
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── Booking summary card ──────────────────────────────────────────────────────

class BookingSummaryCard extends StatelessWidget {
  const BookingSummaryCard({
    super.key,
    required this.serviceName,
    required this.businessName,
    required this.date,
    required this.startTime,
    this.staffName,
    this.amount,
    this.durationMinutes,
  });

  final String serviceName;
  final String businessName;
  final DateTime date;
  final String startTime;
  final String? staffName;
  final double? amount;
  final int? durationMinutes;

  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final scheme = theme.colorScheme;
    final days   = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
    final months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    final dateStr =
        '${days[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:        scheme.primaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(16),
        border:       Border.all(color: scheme.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(serviceName,
              style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(businessName,
              style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.primary, fontWeight: FontWeight.w500)),
          const Divider(height: 24),
          _Row(icon: Icons.calendar_today_outlined, label: dateStr),
          const SizedBox(height: 8),
          _Row(icon: Icons.access_time_outlined,    label: startTime),
          if (durationMinutes != null) ...[
            const SizedBox(height: 8),
            _Row(icon: Icons.timer_outlined,
                label: '$durationMinutes min'),
          ],
          if (staffName != null) ...[
            const SizedBox(height: 8),
            _Row(icon: Icons.person_outline, label: staffName!),
          ],
          if (amount != null) ...[
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total',
                    style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600)),
                Text(
                  'KSh ${amount!.toStringAsFixed(0)}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(children: [
      Icon(icon, size: 16, color: scheme.onSurfaceVariant),
      const SizedBox(width: 10),
      Text(label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant)),
    ]);
  }
}