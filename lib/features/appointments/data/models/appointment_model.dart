import '../../domain/entities/appointment.dart';
import '../../domain/entities/available_slot.dart';

// ── Slot model ────────────────────────────────────────────────────────────────

class SlotModel {
  final String startTime;
  final String endTime;
  final bool isAvailable;
  final String? staffId;
  final String? staffName;

  const SlotModel({
    required this.startTime,
    required this.endTime,
    required this.isAvailable,
    this.staffId,
    this.staffName,
  });

  factory SlotModel.fromJson(Map<String, dynamic> j) => SlotModel(
    startTime:   j['start_time'] as String,
    endTime:     j['end_time']   as String,
    isAvailable: j['is_available'] as bool? ?? true,
    staffId:     j['staff_id']?.toString(),
    staffName:   j['staff_name'] as String?,
  );

  AvailableSlot toEntity() => AvailableSlot(
    startTime:   startTime,
    endTime:     endTime,
    isAvailable: isAvailable,
    staffId:     staffId,
    staffName:   staffName,
  );
}

// ── Appointment model ─────────────────────────────────────────────────────────

class AppointmentModel {
  final String id;
  final String customerId;
  final String businessProfileId;
  final String businessName;
  final String? businessLocationId;
  final String serviceId;
  final String serviceName;
  final String? staffId;
  final String? staffName;
  final String appointmentDate;   
  final String startTime;
  final String endTime;
  final String status;
  final String paymentStatus;
  final double? totalAmount;
  final String? customerNotes;
  final String? businessNotes;
  final String? cancellationReason;
  final String? customerName;
  final String? customerPhone;
  final String createdAt;

  const AppointmentModel({
    required this.id,
    required this.customerId,
    required this.businessProfileId,
    required this.businessName,
    this.businessLocationId,
    required this.serviceId,
    required this.serviceName,
    this.staffId,
    this.staffName,
    required this.appointmentDate,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.paymentStatus,
    this.totalAmount,
    this.customerNotes,
    this.businessNotes,
    this.cancellationReason,
    this.customerName,
    this.customerPhone,
    required this.createdAt,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> j) => AppointmentModel(
    id:                 j['id'].toString(),
    customerId:         j['customer_id'].toString(),
    businessProfileId:  j['business_profile_id'].toString(),
    businessName:       j['business_name'] as String? ?? '',
    businessLocationId: j['business_location_id']?.toString(),
    serviceId:          j['service_id'].toString(),
    serviceName:        j['service_name'] as String? ?? '',
    staffId:            j['staff_id']?.toString(),
    staffName:          j['staff_name'] as String?,
    appointmentDate:    j['appointment_date'] as String,
    startTime:          j['start_time'] as String,
    endTime:            j['end_time'] as String,
    status:             j['status'] as String,
    paymentStatus:      j['payment_status'] as String? ?? 'pending',
    totalAmount:        (j['total_amount'] as num?)?.toDouble(),
    customerNotes:      j['customer_notes'] as String?,
    businessNotes:      j['business_notes'] as String?,
    cancellationReason: j['cancellation_reason'] as String?,
    customerName:       j['customer_name'] as String?,
    customerPhone:      j['customer_phone'] as String?,
    createdAt:          j['created_at'] as String,
  );

  Appointment toEntity() => Appointment(
    id:                 id,
    customerId:         customerId,
    businessProfileId:  businessProfileId,
    businessName:       businessName,
    businessLocationId: businessLocationId,
    serviceId:          serviceId,
    serviceName:        serviceName,
    staffId:            staffId,
    staffName:          staffName,
    appointmentDate:    DateTime.parse(appointmentDate),
    startTime:          startTime,
    endTime:            endTime,
    status:             _parseStatus(status),
    paymentStatus:      _parsePayment(paymentStatus),
    totalAmount:        totalAmount,
    customerNotes:      customerNotes,
    businessNotes:      businessNotes,
    cancellationReason: cancellationReason,
    customerName:       customerName,
    customerPhone:      customerPhone,
    createdAt:          DateTime.parse(createdAt),
  );

  static AppointmentStatus _parseStatus(String s) => switch (s) {
    'confirmed'   => AppointmentStatus.confirmed,
    'in_progress' => AppointmentStatus.inProgress,
    'completed'   => AppointmentStatus.completed,
    'cancelled'   => AppointmentStatus.cancelled,
    'no_show'     => AppointmentStatus.noShow,
    _             => AppointmentStatus.pending,
  };

  static PaymentStatus _parsePayment(String s) => switch (s) {
    'paid'     => PaymentStatus.paid,
    'refunded' => PaymentStatus.refunded,
    _          => PaymentStatus.pending,
  };
}