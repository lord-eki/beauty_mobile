import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/appointment_providers.dart';
import '../widgets/appointment_widgets.dart';

class ConfirmBookingScreen extends ConsumerStatefulWidget {
  const ConfirmBookingScreen({super.key});

  @override
  ConsumerState<ConfirmBookingScreen> createState() =>
      _ConfirmBookingScreenState();
}

class _ConfirmBookingScreenState extends ConsumerState<ConfirmBookingScreen> {
  final _notesCtrl = TextEditingController();

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_notesCtrl.text.isNotEmpty) {
      ref.read(bookingDraftProvider.notifier).setNotes(_notesCtrl.text.trim());
    }
    await ref.read(bookingSubmitProvider.notifier).submit();
  }

  @override
  Widget build(BuildContext context) {
    final draft       = ref.watch(bookingDraftProvider);
    final submitState = ref.watch(bookingSubmitProvider);
    final isLoading   = submitState is BookingLoading;
    final theme       = Theme.of(context);
    final scheme      = theme.colorScheme;

    // Navigate to success on booking completion
    ref.listen<BookingSubmitState>(bookingSubmitProvider, (_, next) {
      if (next is BookingSuccess) {
        context.go('/appointments');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Appointment booked successfully!'),
            backgroundColor: Colors.green[700],
            behavior: SnackBarBehavior.floating,
          ),
        );
        ref.read(bookingSubmitProvider.notifier).reset();
      } else if (next is BookingFailed) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.failure.message),
            backgroundColor: scheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
        ref.read(bookingSubmitProvider.notifier).reset();
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Confirm booking')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Booking summary ──────────────────────────────────────────
            if (draft.serviceName != null && draft.selectedDate != null)
              BookingSummaryCard(
                serviceName:     draft.serviceName!,
                businessName:    draft.businessName ?? '',
                date:            draft.selectedDate!,
                startTime:       draft.selectedSlot?.displayTime ?? '',
                staffName:       draft.staffName,
                amount:          draft.servicePrice,
                durationMinutes: draft.durationMinutes,
              ),

            const SizedBox(height: 28),

            // ── Notes ────────────────────────────────────────────────────
            Text('Notes for the business (optional)',
                style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(
              controller:  _notesCtrl,
              enabled:     !isLoading,
              maxLines:    3,
              decoration: const InputDecoration(
                hintText: 'Any allergies, preferences, or special requests...',
              ),
            ),
            const SizedBox(height: 32),

            // ── Cancellation policy note ─────────────────────────────────
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color:        scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline,
                      size: 18, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Free cancellation up to 24 hours before your appointment.',
                      style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 100),
          ],
        ),
      ),

      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: ElevatedButton(
            onPressed: isLoading ? null : _confirm,
            child: isLoading
                ? const SizedBox(
              height: 22,
              width:  22,
              child:  CircularProgressIndicator(
                  strokeWidth: 2.5, color: Colors.white),
            )
                : const Text('Confirm booking'),
          ),
        ),
      ),
    );
  }
}