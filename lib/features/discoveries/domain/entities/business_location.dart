import 'dart:math' as math;

class BusinessLocation {
  final String id;
  final String businessProfileId;
  final String? name;
  final String address;
  final String city;
  final String county;
  final String? postalCode;
  final double latitude;
  final double longitude;
  final bool isPrimary;
  final bool isActive;

  const BusinessLocation({
    required this.id,
    required this.businessProfileId,
    this.name,
    required this.address,
    required this.city,
    required this.county,
    this.postalCode,
    required this.latitude,
    required this.longitude,
    required this.isPrimary,
    required this.isActive,
  });

  String get displayName => name ?? city;

  double distanceFrom(double lat, double lng) {
    const r = 6371.0;
    final dLat = _toRad(lat - latitude);
    final dLng = _toRad(lng - longitude);
    final a = math.pow(math.sin(dLat / 2), 2) +
        math.cos(_toRad(latitude)) *
            math.cos(_toRad(lat)) *
            math.pow(math.sin(dLng / 2), 2);
    return r * 2 * math.asin(math.sqrt(a));
  }

  static double _toRad(double deg) => deg * math.pi / 180;
}