import '../../domain/entities/business.dart';
import '../../domain/entities/business_location.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/service.dart';
import 'category_model.dart';

// ── Business location model ───────────────────────────────────────────────────

class BusinessLocationModel {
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

  const BusinessLocationModel({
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

  factory BusinessLocationModel.fromJson(Map<String, dynamic> j) =>
      BusinessLocationModel(
        id:                j['id'].toString(),
        businessProfileId: j['business_profile_id'].toString(),
        name:              j['name'] as String?,
        address:           j['address'] as String,
        city:              j['city'] as String,
        county:            j['county'] as String,
        postalCode:        j['postal_code'] as String?,
        latitude:          (j['latitude'] as num).toDouble(),
        longitude:         (j['longitude'] as num).toDouble(),
        isPrimary:         j['is_primary'] as bool? ?? false,
        isActive:          j['is_active'] as bool? ?? true,
      );

  BusinessLocation toEntity() => BusinessLocation(
    id: id, businessProfileId: businessProfileId, name: name,
    address: address, city: city, county: county, postalCode: postalCode,
    latitude: latitude, longitude: longitude,
    isPrimary: isPrimary, isActive: isActive,
  );
}

// ── Service model (embedded in business) ─────────────────────────────────────

class ServiceModel {
  final String id;
  final String businessProfileId;
  final CategoryModel category;
  final String name;
  final String? description;
  final double? priceMin;
  final double? priceMax;
  final int? durationMinutes;
  final List<String> images;
  final bool isHomeService;
  final bool isActive;

  const ServiceModel({
    required this.id,
    required this.businessProfileId,
    required this.category,
    required this.name,
    this.description,
    this.priceMin,
    this.priceMax,
    this.durationMinutes,
    required this.images,
    required this.isHomeService,
    required this.isActive,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> j) => ServiceModel(
    id:                j['id'].toString(),
    businessProfileId: j['business_profile_id'].toString(),
    category:          CategoryModel.fromJson(
        j['category'] as Map<String, dynamic>),
    name:              j['name'] as String,
    description:       j['description'] as String?,
    priceMin:          (j['price_min'] as num?)?.toDouble(),
    priceMax:          (j['price_max'] as num?)?.toDouble(),
    durationMinutes:   j['duration_minutes'] as int?,
    images:            _parseImages(j['images']),
    isHomeService:     j['is_home_service'] as bool? ?? false,
    isActive:          j['is_active'] as bool? ?? true,
  );

  Service toEntity() => Service(
    id: id, businessProfileId: businessProfileId,
    category: category.toEntity(), name: name, description: description,
    priceMin: priceMin, priceMax: priceMax,
    durationMinutes: durationMinutes, images: images,
    isHomeService: isHomeService, isActive: isActive,
  );
}

// ── Business model ────────────────────────────────────────────────────────────

class BusinessModel {
  final String id;
  final String userId;
  final String businessName;
  final String businessType;
  final String? description;
  final String? website;
  final String? instagram;
  final String? whatsapp;
  final double averageRating;
  final int totalReviews;
  final bool isVerified;
  final List<BusinessLocationModel> locations;
  final List<ServiceModel> services;

  const BusinessModel({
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
    required this.services,
  });

  factory BusinessModel.fromJson(Map<String, dynamic> j) => BusinessModel(
    id:            j['id'].toString(),
    userId:        j['user_id'].toString(),
    businessName:  j['business_name'] as String,
    businessType:  j['business_type'] as String,
    description:   j['description'] as String?,
    website:       j['website'] as String?,
    instagram:     j['instagram'] as String?,
    whatsapp:      j['whatsapp'] as String?,
    averageRating: (j['average_rating'] as num?)?.toDouble() ?? 0.0,
    totalReviews:  j['total_reviews'] as int? ?? 0,
    isVerified:    j['is_verified'] as bool? ?? false,
    locations:     _parseLocations(j['locations']),
    services:      _parseServices(j['services']),
  );

  Map<String, dynamic> toHive() => {
    'id': id, 'user_id': userId, 'business_name': businessName,
    'business_type': businessType, 'description': description,
    'average_rating': averageRating, 'total_reviews': totalReviews,
    'is_verified': isVerified,
    'locations': locations.map((l) => {
      'id': l.id, 'business_profile_id': l.businessProfileId,
      'name': l.name, 'address': l.address, 'city': l.city,
      'county': l.county, 'latitude': l.latitude, 'longitude': l.longitude,
      'is_primary': l.isPrimary, 'is_active': l.isActive,
    }).toList(),
  };

  factory BusinessModel.fromHive(Map<dynamic, dynamic> map) =>
      BusinessModel.fromJson(Map<String, dynamic>.from(map));

  Business toEntity() => Business(
    id:            id,
    userId:        userId,
    businessName:  businessName,
    businessType:  _parseType(businessType),
    description:   description,
    website:       website,
    instagram:     instagram,
    whatsapp:      whatsapp,
    averageRating: averageRating,
    totalReviews:  totalReviews,
    isVerified:    isVerified,
    locations:     locations.map((l) => l.toEntity()).toList(),
    services:      services.map((s) => s.toEntity()).toList(),
    thumbnailUrl:  services.isNotEmpty
        ? services.first.images.isNotEmpty
        ? services.first.images.first
        : null
        : null,
  );

  static BusinessType _parseType(String t) => switch (t) {
    'products' => BusinessType.products,
    'both'     => BusinessType.both,
    _          => BusinessType.services,
  };

  static List<BusinessLocationModel> _parseLocations(dynamic raw) {
    if (raw is! List) return [];
    return raw
        .map((e) => BusinessLocationModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  static List<ServiceModel> _parseServices(dynamic raw) {
    if (raw is! List) return [];
    return raw
        .map((e) => ServiceModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}

List<String> _parseImages(dynamic raw) {
  if (raw is List) return raw.map((e) => e.toString()).toList();
  return [];
}