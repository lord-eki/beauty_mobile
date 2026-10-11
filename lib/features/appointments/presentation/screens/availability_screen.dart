import '../../../../core/errors/failures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/appointment_providers.dart';
import '../widgets/appointment_widgets.dart';
import '../../domain/entities/available_slot.dart';
import '../../../../core/router/app_router.dart';

class AvailabilityScreen extends ConsumerStatefulWidget {
  const AvailabilityScreen({
    super.key,
    required this.serviceId,
    required this.businessId,
    required this.serviceName,
    required this.businessName,
    this.servicePrice,
    this.durationMinutes,
  });

  final String serviceId;
  final String businessId;
  final String serviceName;
  final String businessName;
  final double? servicePrice;
  final int? durationMinutes;

  @override
  ConsumerState<AvailabilityScreen> createState() => _AvailabilityScreenState();
}

class _AvailabilityScreenState extends ConsumerState<AvailabilityScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Initialise the booking draft with service info
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(bookingDraftProvider.notifier).initFromService(
        businessId:      widget.businessId,
        businessName:    widget.businessName,
        serviceId:       widget.serviceId,
        serviceName:     widget.serviceName,
        servicePrice:    widget.servicePrice,
        durationMinutes: widget.durationMinutes,
      );
    });
  }

  void _onDateSelected(DateTime date) {
    setState(() => _selectedDate = date);
    ref.read(bookingDraftProvider.notifier).selectDate(date);
  }

  void _onSlotSelected(AvailableSlot slot) {
    ref.read(bookingDraftProvider.notifier).selectSlot(slot);
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(bookingDraftProvider);
    final params = AvailabilityParams(
      businessId: widget.businessId,
      serviceId:  widget.serviceId,
      date:       _selectedDate,
    );
    final availability = ref.watch(availabilityProvider(params));
    final theme  = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Choose a time')),
      body: CustomScrollView(
        slivers: [
          // ── Service info ─────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.serviceName,
                      style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700)),
                  Text(widget.businessName,
                      style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.primary)),
                  if (widget.servicePrice != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'KSh ${widget.servicePrice!.toStringAsFixed(0)}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // ── Date picker row ──────────────────────────────────────────
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                  child: Text('Select date',
                      style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600)),
                ),
                _DateStrip(
                  selectedDate: _selectedDate,
                  onDateSelected: _onDateSelected,
                ),
              ],
            ),
          ),

          // ── Slots ────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
              child: Text('Available times',
                  style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600)),
            ),
          ),

          SliverToBoxAdapter(
            child: availability.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (err, _) => Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.error_outline,
                        size: 48, color: scheme.onSurfaceVariant),
                    const SizedBox(height: 12),
                    Text(err is Failure ? err.message : 'Could not load available times',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: scheme.onSurfaceVariant)),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () =>
                          ref.invalidate(availabilityProvider(params)),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
              data: (slots) => SlotGrid(
                slots:        slots,
                selectedSlot: draft.selectedSlot,
                onSlotTap:    _onSlotSelected,
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),

      // ── Continue button ────────────────────────────────────────────────────
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: ElevatedButton(
            onPressed: draft.selectedSlot != null
                ? () => context.push(AppRoutes.confirmBooking)
                : null,
            child: const Text('Continue'),
          ),
        ),
      ),
    );
  }
}

// ── Horizontal date strip ─────────────────────────────────────────────────────

class _DateStrip extends StatelessWidget {
  const _DateStrip({
    required this.selectedDate,
    required this.onDateSelected,
  });

  final DateTime selectedDate;
  final void Function(DateTime) onDateSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final today  = DateTime.now();
    // Today + the next 13 days (times that already passed are hidden by the server)
    final dates  = List.generate(14, (i) => today.add(Duration(days: i)));
    final days   = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
    final months = ['Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'];

    return SizedBox(
      height: 76,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding:         const EdgeInsets.symmetric(horizontal: 16),
        itemCount:       dates.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final date       = dates[i];
          final isSelected = date.day == selectedDate.day &&
              date.month == selectedDate.month;
          return GestureDetector(
            onTap: () => onDateSelected(date),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width:  58,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color:        isSelected ? scheme.primary : scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    days[date.weekday - 1],
                    style: TextStyle(
                      fontSize:   11,
                      fontWeight: FontWeight.w500,
                      color: isSelected
                          ? scheme.onPrimary.withValues(alpha: 0.8)
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${date.day}',
                    style: TextStyle(
                      fontSize:   18,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? scheme.onPrimary : scheme.onSurface,
                    ),
                  ),
                  Text(
                    months[date.month - 1],
                    style: TextStyle(
                      fontSize: 10,
                      color: isSelected
                          ? scheme.onPrimary.withValues(alpha: 0.8)
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}