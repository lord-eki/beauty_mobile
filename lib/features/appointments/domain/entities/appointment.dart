enum AppointmentStatus {
  pending,
  confirmed,
  inProgress,
  completed,
  cancelled,
  noShow,
}

enum PaymentStatus { pending, paid, refunded }

extension AppointmentStatusX on AppointmentStatus {
  String get label => switch (this) {
    AppointmentStatus.pending    => 'Pending',
    AppointmentStatus.confirmed  => 'Confirmed',
    AppointmentStatus.inProgress => 'In Progress',
    AppointmentStatus.completed  => 'Completed',
    AppointmentStatus.cancelled  => 'Cancelled',
    AppointmentStatus.noShow     => 'No Show',
  };

  bool get isActive =>
      this == AppointmentStatus.pending ||
          this == AppointmentStatus.confirmed ||
          this == AppointmentStatus.inProgress;

  bool get canCancel =>
      this == AppointmentStatus.pending ||
          this == AppointmentStatus.confirmed;
}

class Appointment {
  final String id;
  final String customerId;
  final String businessProfileId;
  final String businessName;
  final String? businessLocationId;
  final String serviceId;
  final String serviceName;
  final String? staffId;
  final String? staffName;
  final DateTime appointmentDate;
  final String startTime;
  final String endTime;   
  final AppointmentStatus status;
  final PaymentStatus paymentStatus;
  final double? totalAmount;
  final String? customerNotes;
  final String? businessNotes;
  final String? cancellationReason;
  final DateTime createdAt;

  const Appointment({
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
    required this.createdAt,
  });

  /// Display date + time e.g. "Mon, 14 Apr · 9:00 AM"
  String get displayDateTime {
    final days   = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
    final months = ['Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'];
    final day = days[appointmentDate.weekday - 1];
    final mon = months[appointmentDate.month - 1];
    return '$day, ${appointmentDate.day} $mon · $startTime';
  }

  bool get isUpcoming =>
      appointmentDate.isAfter(DateTime.now()) && status.isActive;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Appointment && other.id == id);

  @override
  int get hashCode => id.hashCode;
}