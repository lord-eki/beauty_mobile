import '../datasources/appointment_remote_datasource.dart';
import '../../domain/entities/appointment.dart';
import '../../domain/entities/available_slot.dart';
import '../../domain/entities/booking_draft.dart';
import '../../domain/repositories/i_appointment_repository.dart';
import '../../../../core/errors/failures.dart';

class AppointmentRepositoryImpl implements IAppointmentRepository {
  const AppointmentRepositoryImpl({
    required AppointmentRemoteDataSource remoteDataSource,
  }) : _remote = remoteDataSource;

  final AppointmentRemoteDataSource _remote;

  @override
  Future<({List<AvailableSlot>? slots, Failure? failure})> getAvailableSlots({
    required String businessId,
    required String serviceId,
    required DateTime date,
  }) async {
    final result = await _remote.getAvailableSlots(
      businessId: businessId,
      serviceId:  serviceId,
      date:       date,
    );
    if (result.failure != null) return (slots: null, failure: result.failure);
    return (
    slots:   result.slots!.map((s) => s.toEntity()).toList(),
    failure: null,
    );
  }

  @override
  Future<({Appointment? appointment, Failure? failure})> bookAppointment(
      BookingDraft draft,
      ) async {
    final result = await _remote.bookAppointment(draft);
    if (result.failure != null) return (appointment: null, failure: result.failure);
    return (appointment: result.appointment!.toEntity(), failure: null);
  }

  @override
  Future<({List<Appointment>? appointments, Failure? failure})>
  getMyAppointments() async {
    final result = await _remote.getMyAppointments();
    if (result.failure != null) return (appointments: null, failure: result.failure);
    return (
    appointments: result.appointments!.map((a) => a.toEntity()).toList(),
    failure:      null,
    );
  }

  @override
  Future<({List<Appointment>? appointments, Failure? failure})>
  getBusinessAppointments() async {
    final result = await _remote.getBusinessAppointments();
    if (result.failure != null) return (appointments: null, failure: result.failure);
    return (
    appointments: result.appointments!.map((a) => a.toEntity()).toList(),
    failure:      null,
    );
  }

  @override
  Future<({bool? success, Failure? failure})> cancelAppointment({
    required String appointmentId,
    String? reason,
  }) async {
    final result = await _remote.cancelAppointment(
      appointmentId: appointmentId,
      reason:        reason,
    );
    return (success: result.success, failure: result.failure);
  }

  @override
  Future<({Appointment? appointment, Failure? failure})> updateAppointmentStatus({
    required String appointmentId,
    required AppointmentStatus status,
    String? businessNotes,
  }) async {
    final result = await _remote.updateAppointmentStatus(
      appointmentId: appointmentId,
      status:        status,
      businessNotes: businessNotes,
    );
    if (result.failure != null) return (appointment: null, failure: result.failure);
    return (appointment: result.appointment!.toEntity(), failure: null);
  }
}