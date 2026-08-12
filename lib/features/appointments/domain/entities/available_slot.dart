class AvailableSlot {
  final String startTime;
  final String endTime;
  final bool isAvailable;
  final String? staffId;
  final String? staffName;

  const AvailableSlot({
    required this.startTime,
    required this.endTime,
    required this.isAvailable,
    this.staffId,
    this.staffName,
  });

  String get displayTime {
    final parts = startTime.split(':');
    final hour  = int.parse(parts[0]);
    final min   = parts[1];
    final period = hour < 12 ? 'AM' : 'PM';
    final h12    = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    return '$h12:$min $period';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          (other is AvailableSlot &&
              other.startTime == startTime &&
              other.staffId == staffId);

  @override
  int get hashCode => Object.hash(startTime, staffId);
}

class AvailabilityParams {
  final String businessId;
  final String serviceId;
  final DateTime date;

  const AvailabilityParams({
    required this.businessId,
    required this.serviceId,
    required this.date,
  });

  String get cacheKey =>
      '${businessId}_${serviceId}_${date.year}-${date.month}-${date.day}';

  @override
  bool operator ==(Object other) =>
      other is AvailabilityParams && other.cacheKey == cacheKey;

  @override
  int get hashCode => cacheKey.hashCode;
}