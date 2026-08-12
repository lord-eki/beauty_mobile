import '../entities/appointment.dart';
import '../entities/available_slot.dart';
import '../entities/booking_draft.dart';
import '../../../../core/errors/failures.dart';

abstract class IAppointmentRepository {
  /// GET /api/business/{id}/availability?date=&service_id=
  Future<({List<AvailableSlot>? slots, Failure? failure})> getAvailableSlots({
    required String businessId,
    required String serviceId,
    required DateTime date,
  });

  /// POST /api/appointments
  Future<({Appointment? appointment, Failure? failure})> bookAppointment(
      BookingDraft draft,
      );

  /// GET /api/appointments  (customer's own appointments)
  Future<({List<Appointment>? appointments, Failure? failure})>
  getMyAppointments();

  /// GET /api/business/appointments  (business sees incoming bookings)
  Future<({List<Appointment>? appointments, Failure? failure})>
  getBusinessAppointments();

  /// DELETE /api/appointments/{id}
  Future<({bool? success, Failure? failure})> cancelAppointment({
    required String appointmentId,
    String? reason,
  });

  /// PUT /api/appointments/{id}  (business confirms / marks complete)
  Future<({Appointment? appointment, Failure? failure})> updateAppointmentStatus({
    required String appointmentId,
    required AppointmentStatus status,
    String? businessNotes,
  });
}