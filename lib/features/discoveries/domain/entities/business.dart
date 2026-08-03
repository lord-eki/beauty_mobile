import 'package:beauty_app/features/discoveries/domain/entities/service.dart';

import 'business_location.dart';

enum BusinessType { services, products, both }

class Business {
  final String id;
  final String userId;
  final String businessName;
  final BusinessType businessType;
  final String? description;
  final String? website;
  final String? instagram;
  final String? whatsapp;
  final double averageRating;
  final int totalReviews;
  final bool isVerified;
  final List<BusinessLocation> locations;
  final List<Service> services;
  final String? thumbnailUrl;

  const Business({
    required this.id,
    required this.userId,
    required this.businessName,
    required this.businessType,
    this.description,
    this.website,
    this.instagram,
    this.whatsapp,
    required this.averageRating,
    required this.totalReviews,
    required this.isVerified,
    required this.locations,
    this.services = const [],
    this.thumbnailUrl,
  });

  BusinessLocation? get primaryLocation {
    if (locations.isEmpty) return null;
    try {
      return locations.firstWhere((l) => l.isPrimary);
    } catch (_) {
      return locations.first;
    }
  }

  String? get city => primaryLocation?.city;

  bool get hasServices =>
      businessType == BusinessType.services || businessType == BusinessType.both;
  bool get hasProducts =>
      businessType == BusinessType.products || businessType == BusinessType.both;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Business && other.id == id);

  @override
  int get hashCode => id.hashCode;
}