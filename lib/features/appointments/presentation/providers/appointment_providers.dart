import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/appointment_remote_datasource.dart';
import '../../data/repositories/appointment_repository_impl.dart';
import '../../domain/entities/appointment.dart';
import '../../domain/entities/available_slot.dart';
import '../../domain/entities/booking_draft.dart';
import '../../domain/repositories/i_appointment_repository.dart';
import '../../domain/usecases/appointment_usecases.dart';
import '../../../../core/errors/failures.dart';
import '../../../../shared/providers/core_providers.dart';

// ── Dependency wiring ─────────────────────────────────────────────────────────

final appointmentRemoteDsProvider = Provider<AppointmentRemoteDataSource>(
      (ref) => AppointmentRemoteDataSource(ref.watch(dioProvider)),
);

final appointmentRepositoryProvider = Provider<IAppointmentRepository>(
      (ref) => AppointmentRepositoryImpl(
    remoteDataSource: ref.watch(appointmentRemoteDsProvider),
  ),
);

final getAvailableSlotsUseCaseProvider = Provider<GetAvailableSlotsUseCase>(
      (ref) => GetAvailableSlotsUseCase(ref.watch(appointmentRepositoryProvider)),
);
final bookAppointmentUseCaseProvider = Provider<BookAppointmentUseCase>(
      (ref) => BookAppointmentUseCase(ref.watch(appointmentRepositoryProvider)),
);
final getMyAppointmentsUseCaseProvider = Provider<GetMyAppointmentsUseCase>(
      (ref) => GetMyAppointmentsUseCase(ref.watch(appointmentRepositoryProvider)),
);
final getBusinessAppointmentsUseCaseProvider =
Provider<GetBusinessAppointmentsUseCase>(
      (ref) =>
      GetBusinessAppointmentsUseCase(ref.watch(appointmentRepositoryProvider)),
);
final cancelAppointmentUseCaseProvider = Provider<CancelAppointmentUseCase>(
      (ref) => CancelAppointmentUseCase(ref.watch(appointmentRepositoryProvider)),
);
final updateStatusUseCaseProvider = Provider<UpdateAppointmentStatusUseCase>(
      (ref) =>
      UpdateAppointmentStatusUseCase(ref.watch(appointmentRepositoryProvider)),
);

// ─────────────────────────────────────────────────────────────────────────────
// AVAILABILITY — family provider
//
// Each unique (businessId + serviceId + date) combination is its own provider.
// When the user taps a different date, a new provider instance is created for
// that date. The old date's provider stays cached so switching back is instant.
// ─────────────────────────────────────────────────────────────────────────────

final availabilityProvider = AsyncNotifierProvider.family<
    AvailabilityNotifier, List<AvailableSlot>, AvailabilityParams>(
      (arg) => AvailabilityNotifier(arg),
);

class AvailabilityNotifier extends AsyncNotifier<List<AvailableSlot>> {
  AvailabilityNotifier(this.params);
  final AvailabilityParams params;

  @override
  Future<List<AvailableSlot>> build() async {
    final result = await ref.read(getAvailableSlotsUseCaseProvider).call(
      businessId: params.businessId,
      serviceId:  params.serviceId,
      date:       params.date,
    );
    if (result.failure != null) throw result.failure!;
    return result.slots!;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BOOKING DRAFT — ephemeral wizard state
//
// This notifier holds the in-progress booking as the user moves through
// the wizard screens. It is NOT persisted anywhere.
// Screen 1 (availability) sets date + slot.
// Screen 2 (confirm) reads everything and submits.
// After booking completes or user cancels, we call reset().
// ─────────────────────────────────────────────────────────────────────────────

final bookingDraftProvider =
NotifierProvider<BookingDraftNotifier, BookingDraft>(
  BookingDraftNotifier.new,
);

class BookingDraftNotifier extends Notifier<BookingDraft> {
  @override
  BookingDraft build() => const BookingDraft();

  void initFromService({
    required String businessId,
    required String businessName,
    required String serviceId,
    required String serviceName,
    double? servicePrice,
    int? durationMinutes,
    String? locationId,
  }) {
    state = BookingDraft(
      businessId:      businessId,
      businessName:    businessName,
      serviceId:       serviceId,
      serviceName:     serviceName,
      servicePrice:    servicePrice,
      durationMinutes: durationMinutes,
      locationId:      locationId,
    );
  }

  void selectDate(DateTime date) {
    // Selecting a new date clears the previously selected slot
    // because slots differ per day
    state = state.copyWith(selectedDate: date, selectedSlot: null);
  }

  void selectSlot(AvailableSlot slot) {
    state = state.copyWith(selectedSlot: slot);
  }

  void selectStaff({required String staffId, required String staffName}) {
    state = state.copyWith(staffId: staffId, staffName: staffName);
  }

  void setNotes(String notes) {
    state = state.copyWith(customerNotes: notes);
  }

  void reset() {
    state = const BookingDraft();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BOOKING SUBMISSION STATE
// ─────────────────────────────────────────────────────────────────────────────

sealed class BookingSubmitState {}
class BookingIdle     extends BookingSubmitState {}
class BookingLoading  extends BookingSubmitState {}
class BookingSuccess  extends BookingSubmitState {
  final Appointment appointment;
  BookingSuccess(this.appointment);
}
class BookingFailed   extends BookingSubmitState {
  final Failure failure;
  BookingFailed(this.failure);
}

final bookingSubmitProvider =
NotifierProvider<BookingSubmitNotifier, BookingSubmitState>(
  BookingSubmitNotifier.new,
);

class BookingSubmitNotifier extends Notifier<BookingSubmitState> {
  @override
  BookingSubmitState build() => BookingIdle();

  Future<void> submit() async {
    final draft = ref.read(bookingDraftProvider);
    if (!draft.isReadyToBook) return;

    state = BookingLoading();

    final result =
    await ref.read(bookAppointmentUseCaseProvider).call(draft);

    if (result.failure != null) {
      state = BookingFailed(result.failure!);
      return;
    }

    // Invalidate the appointments list so it refreshes on next view
    ref.invalidate(myAppointmentsProvider);

    // Clear the draft — booking is done
    ref.read(bookingDraftProvider.notifier).reset();

    state = BookingSuccess(result.appointment!);
  }

  void reset() => state = BookingIdle();
}

// ─────────────────────────────────────────────────────────────────────────────
// MY APPOINTMENTS (customer view)
//
// Supports optimistic cancellation:
// When cancel() is called we immediately remove the appointment from the list
// so the UI responds instantly. If the API call fails we restore it.
// ─────────────────────────────────────────────────────────────────────────────

final myAppointmentsProvider =
AsyncNotifierProvider<MyAppointmentsNotifier, List<Appointment>>(
  MyAppointmentsNotifier.new,
);

class MyAppointmentsNotifier extends AsyncNotifier<List<Appointment>> {
  @override
  Future<List<Appointment>> build() async {
    final result = await ref.read(getMyAppointmentsUseCaseProvider).call();
    if (result.failure != null) throw result.failure!;
    return result.appointments!;
  }

  /// Optimistic cancel — removes from list immediately, restores on failure.
  Future<Failure?> cancel({
    required String appointmentId,
    String? reason,
  }) async {
    // Snapshot current list before removing
    final previous = state.value ?? [];

    // Immediately update UI — remove the cancelled appointment
    state = AsyncData(
      previous.where((a) => a.id != appointmentId).toList(),
    );

    // Fire API call
    final result = await ref.read(cancelAppointmentUseCaseProvider).call(
      appointmentId: appointmentId,
      reason:        reason,
    );

    if (result.failure != null) {
      // Restore original list on failure
      state = AsyncData(previous);
      return result.failure;
    }

    return null; // success
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final result = await ref.read(getMyAppointmentsUseCaseProvider).call();
      if (result.failure != null) throw result.failure!;
      return result.appointments!;
    });
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BUSINESS APPOINTMENTS (provider dashboard view)
// ─────────────────────────────────────────────────────────────────────────────

final businessAppointmentsProvider =
AsyncNotifierProvider<BusinessAppointmentsNotifier, List<Appointment>>(
  BusinessAppointmentsNotifier.new,
);

class BusinessAppointmentsNotifier extends AsyncNotifier<List<Appointment>> {
  @override
  Future<List<Appointment>> build() async {
    final result =
    await ref.read(getBusinessAppointmentsUseCaseProvider).call();
    if (result.failure != null) throw result.failure!;
    return result.appointments!;
  }

  /// The business records that the customer paid (after the service).
  Future<Failure?> recordPayment(
    String appointmentId, {
    required String method,
    double? amount,
    String? reference,
  }) async {
    final r = await ref.read(appointmentRemoteDsProvider).recordAppointmentPayment(
          appointmentId: appointmentId,
          method: method,
          amount: amount,
          reference: reference,
        );
    if (r.failure != null) return r.failure;
    final updated = r.appointment!.toEntity();
    final current = state.value ?? [];
    state = AsyncData(
        current.map((a) => a.id == appointmentId ? updated : a).toList());
    return null;
  }

  /// Update a single appointment's status (confirm, complete, no-show).
  Future<Failure?> updateStatus({
    required String appointmentId,
    required AppointmentStatus status,
    String? businessNotes,
  }) async {
    final result = await ref.read(updateStatusUseCaseProvider).call(
      appointmentId: appointmentId,
      status:        status,
      businessNotes: businessNotes,
    );

    if (result.failure != null) return result.failure;

    // Replace the updated appointment in the local list
    final current = state.value ?? [];
    state = AsyncData(
      current
          .map((a) => a.id == appointmentId ? result.appointment! : a)
          .toList(),
    );

    return null;
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final result =
      await ref.read(getBusinessAppointmentsUseCaseProvider).call();
      if (result.failure != null) throw result.failure!;
      return result.appointments!;
    });
  }
}