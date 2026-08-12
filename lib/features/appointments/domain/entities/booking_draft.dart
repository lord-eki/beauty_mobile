import 'available_slot.dart';


class BookingDraft {
  final String? businessId;
  final String? businessName;
  final String? serviceId;
  final String? serviceName;
  final double? servicePrice;
  final int? durationMinutes;
  final String? staffId;
  final String? staffName;
  final DateTime? selectedDate;
  final AvailableSlot? selectedSlot;
  final String? locationId;
  final String? customerNotes;

  const BookingDraft({
    this.businessId,
    this.businessName,
    this.serviceId,
    this.serviceName,
    this.servicePrice,
    this.durationMinutes,
    this.staffId,
    this.staffName,
    this.selectedDate,
    this.selectedSlot,
    this.locationId,
    this.customerNotes,
  });

  /// True when enough data is present to submit the booking.
  bool get isReadyToBook =>
      businessId != null &&
          serviceId != null &&
          selectedDate != null &&
          selectedSlot != null;

  BookingDraft copyWith({
    String? businessId,
    String? businessName,
    String? serviceId,
    String? serviceName,
    double? servicePrice,
    int? durationMinutes,
    String? staffId,
    String? staffName,
    DateTime? selectedDate,
    AvailableSlot? selectedSlot,
    String? locationId,
    String? customerNotes,
  }) {
    return BookingDraft(
      businessId:      businessId      ?? this.businessId,
      businessName:    businessName    ?? this.businessName,
      serviceId:       serviceId       ?? this.serviceId,
      serviceName:     serviceName     ?? this.serviceName,
      servicePrice:    servicePrice    ?? this.servicePrice,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      staffId:         staffId         ?? this.staffId,
      staffName:       staffName       ?? this.staffName,
      selectedDate:    selectedDate    ?? this.selectedDate,
      selectedSlot:    selectedSlot    ?? this.selectedSlot,
      locationId:      locationId      ?? this.locationId,
      customerNotes:   customerNotes   ?? this.customerNotes,
    );
  }
}