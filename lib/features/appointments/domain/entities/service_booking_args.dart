
class ServiceBookingArgs {
  const ServiceBookingArgs({
    required this.businessId,
    required this.serviceName,
    required this.businessName,
    this.servicePrice,
    this.durationMinutes,
  });

  final String businessId;
  final String serviceName;
  final String businessName;
  final double? servicePrice;
  final int? durationMinutes;
}