import 'package:dio/dio.dart';
import '../models/appointment_model.dart';
import '../../domain/entities/appointment.dart';
import '../../domain/entities/booking_draft.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failures.dart';

class AppointmentRemoteDataSource {
  const AppointmentRemoteDataSource(this._dio);
  final Dio _dio;

  // GET /api/public/business/{id}/availability?date=YYYY-MM-DD&service_id=
  Future<({List<SlotModel>? slots, Failure? failure})> getAvailableSlots({
    required String businessId,
    required String serviceId,
    required DateTime date,
  }) async {
    try {
      final dateStr =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final res = await _dio.get(
        '/public/business/$businessId/availability',
        queryParameters: {'date': dateStr, 'service_id': serviceId},
      );
      final list = res.data['data'] as List;
      return (
      slots: list
          .map((e) => SlotModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      failure: null,
      );
    } on DioException catch (e) {
      return (slots: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (slots: null, failure: UnknownFailure(e.toString()));
    }
  }

  // POST /api/appointments
  Future<({AppointmentModel? appointment, Failure? failure})> bookAppointment(
      BookingDraft draft,
      ) async {
    try {
      final dateStr = draft.selectedDate != null
          ? '${draft.selectedDate!.year}-${draft.selectedDate!.month.toString().padLeft(2, '0')}-${draft.selectedDate!.day.toString().padLeft(2, '0')}'
          : '';
      final res = await _dio.post('/appointments', data: {
        'business_profile_id':  draft.businessId,
        'service_id':           draft.serviceId,
        'staff_id':             draft.staffId,
        'business_location_id': draft.locationId,
        'appointment_date':     dateStr,
        'start_time':           draft.selectedSlot?.startTime,
        'end_time':             draft.selectedSlot?.endTime,
        'customer_notes':       draft.customerNotes,
        'total_amount':         draft.servicePrice,
      });
      final data = res.data['data'] as Map<String, dynamic>;
      return (
      appointment: AppointmentModel.fromJson(data),
      failure:     null,
      );
    } on DioException catch (e) {
      return (appointment: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (appointment: null, failure: UnknownFailure(e.toString()));
    }
  }

  // GET /api/appointments
  Future<({List<AppointmentModel>? appointments, Failure? failure})>
  getMyAppointments() async {
    try {
      final res  = await _dio.get('/appointments');
      final list = res.data['data'] as List;
      return (
      appointments: list
          .map((e) => AppointmentModel.fromJson(
        Map<String, dynamic>.from(e as Map),
      ))
          .toList(),
      failure: null,
      );
    } on DioException catch (e) {
      return (appointments: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (appointments: null, failure: UnknownFailure(e.toString()));
    }
  }

  // GET /api/business/appointments
  Future<({List<AppointmentModel>? appointments, Failure? failure})>
  getBusinessAppointments() async {
    try {
      final res  = await _dio.get('/business/appointments');
      final list = res.data['data'] as List;
      return (
      appointments: list
          .map((e) => AppointmentModel.fromJson(
        Map<String, dynamic>.from(e as Map),
      ))
          .toList(),
      failure: null,
      );
    } on DioException catch (e) {
      return (appointments: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (appointments: null, failure: UnknownFailure(e.toString()));
    }
  }

  // POST /api/business/appointments/{id}/payment — business records payment
  Future<({AppointmentModel? appointment, Failure? failure})>
  recordAppointmentPayment({
    required String appointmentId,
    required String method,
    double? amount,
    String? reference,
  }) async {
    try {
      final res = await _dio.post(
        '/business/appointments/$appointmentId/payment',
        data: {
          'method': method,
          'amount': ?amount,
          'reference': ?reference,
        },
      );
      final data = Map<String, dynamic>.from(res.data['data'] as Map);
      return (appointment: AppointmentModel.fromJson(data), failure: null);
    } on DioException catch (e) {
      return (appointment: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (appointment: null, failure: UnknownFailure(e.toString()));
    }
  }

  // DELETE /api/appointments/{id}
  Future<({bool success, Failure? failure})> cancelAppointment({
    required String appointmentId,
    String? reason,
  }) async {
    try {
      await _dio.delete(
        '/appointments/$appointmentId',
        data: reason != null ? {'cancellation_reason': reason} : null,
      );
      return (success: true, failure: null);
    } on DioException catch (e) {
      return (success: false, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (success: false, failure: UnknownFailure(e.toString()));
    }
  }

  // PUT /api/appointments/{id}/status
  Future<({AppointmentModel? appointment, Failure? failure})>
  updateAppointmentStatus({
    required String appointmentId,
    required AppointmentStatus status,
    String? businessNotes,
  }) async {
    try {
      final statusStr = switch (status) {
        AppointmentStatus.confirmed  => 'confirmed',
        AppointmentStatus.inProgress => 'in_progress',
        AppointmentStatus.completed  => 'completed',
        AppointmentStatus.cancelled  => 'cancelled',
        AppointmentStatus.noShow     => 'no_show',
        _                            => 'pending',
      };
      final res = await _dio.put(
        '/appointments/$appointmentId',
        data: {
          'status':         statusStr,
          'business_notes': ?businessNotes,
        },
      );
      final data = res.data['data'] as Map<String, dynamic>;
      return (appointment: AppointmentModel.fromJson(data), failure: null);
    } on DioException catch (e) {
      return (appointment: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (appointment: null, failure: UnknownFailure(e.toString()));
    }
  }
}