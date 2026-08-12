import '../entities/appointment.dart';
import '../entities/available_slot.dart';
import '../entities/booking_draft.dart';
import '../repositories/i_appointment_repository.dart';
import '../../../../core/errors/failures.dart';

class GetAvailableSlotsUseCase {
  const GetAvailableSlotsUseCase(this._repo);
  final IAppointmentRepository _repo;

  Future<({List<AvailableSlot>? slots, Failure? failure})> call({
    required String businessId,
    required String serviceId,
    required DateTime date,
  }) =>
      _repo.getAvailableSlots(
        businessId: businessId,
        serviceId:  serviceId,
        date:       date,
      );
}

class BookAppointmentUseCase {
  const BookAppointmentUseCase(this._repo);
  final IAppointmentRepository _repo;

  Future<({Appointment? appointment, Failure? failure})> call(
      BookingDraft draft,
      ) =>
      _repo.bookAppointment(draft);
}

class GetMyAppointmentsUseCase {
  const GetMyAppointmentsUseCase(this._repo);
  final IAppointmentRepository _repo;

  Future<({List<Appointment>? appointments, Failure? failure})> call() =>
      _repo.getMyAppointments();
}

class GetBusinessAppointmentsUseCase {
  const GetBusinessAppointmentsUseCase(this._repo);
  final IAppointmentRepository _repo;

  Future<({List<Appointment>? appointments, Failure? failure})> call() =>
      _repo.getBusinessAppointments();
}

class CancelAppointmentUseCase {
  const CancelAppointmentUseCase(this._repo);
  final IAppointmentRepository _repo;

  Future<({bool? success, Failure? failure})> call({
    required String appointmentId,
    String? reason,
  }) =>
      _repo.cancelAppointment(
        appointmentId: appointmentId,
        reason:        reason,
      );
}

class UpdateAppointmentStatusUseCase {
  const UpdateAppointmentStatusUseCase(this._repo);
  final IAppointmentRepository _repo;

  Future<({Appointment? appointment, Failure? failure})> call({
    required String appointmentId,
    required AppointmentStatus status,
    String? businessNotes,
  }) =>
      _repo.updateAppointmentStatus(
        appointmentId: appointmentId,
        status:        status,
        businessNotes: businessNotes,
      );
}