import '../../domain/entities/business_profile.dart';

class BusinessProfileModel {
  final String id;
  final String userId;
  final String businessName;
  final String businessType;
  final String? description;
  final String? website;
  final String? instagram;
  final String? facebook;
  final String? whatsapp;
  final double averageRating;
  final int totalReviews;
  final bool isVerified;
  final Map<String, dynamic>? businessHours;
  final String? subscriptionStatus;
  final String? subscriptionEndDate;

  const BusinessProfileModel({
    required this.id,
    required this.userId,
    required this.businessName,
    required this.businessType,
    this.description,
    this.website,
    this.instagram,
    this.facebook,
    this.whatsapp,
    required this.averageRating,
    required this.totalReviews,
    required this.isVerified,
    this.businessHours,
    this.subscriptionStatus,
    this.subscriptionEndDate,
  });

  factory BusinessProfileModel.fromJson(Map<String, dynamic> j) {
 
    Map<String, dynamic>? parsedBusinessHours;

    final hours = j['business_hours'];

    if (hours is Map) {
      parsedBusinessHours = Map<String, dynamic>.from(hours);
    }

    return BusinessProfileModel(
      id: j['id']?.toString() ?? '',
      userId: j['user_id']?.toString() ?? '',
      businessName: j['business_name'] as String? ?? '',
      businessType: j['business_type'] as String? ?? '',
      description: j['description'] as String?,
      website: j['website'] as String?,
      instagram: j['instagram'] as String?,
      facebook: j['facebook'] as String?,
      whatsapp: j['whatsapp'] as String?,
      averageRating: (j['average_rating'] as num?)?.toDouble() ?? 0.0,
      totalReviews: (j['total_reviews'] as num?)?.toInt() ?? 0,
      isVerified: j['is_verified'] as bool? ?? false,
      businessHours: parsedBusinessHours,
      subscriptionStatus: j['subscription_status'] as String?,
      subscriptionEndDate: j['subscription_end_date'] as String?,
    );
  }

  /// Used for the local Hive cache. Keys mirror [fromJson].
  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'business_name': businessName,
    'business_type': businessType,
    'description': description,
    'website': website,
    'instagram': instagram,
    'facebook': facebook,
    'whatsapp': whatsapp,
    'average_rating': averageRating,
    'total_reviews': totalReviews,
    'is_verified': isVerified,
    'business_hours': businessHours,
    'subscription_status': subscriptionStatus,
    'subscription_end_date': subscriptionEndDate,
  };

  BusinessProfile toEntity() => BusinessProfile(
    id: id,
    userId: userId,
    businessName: businessName,
    businessType: businessType,
    description: description,
    website: website,
    instagram: instagram,
    facebook: facebook,
    whatsapp: whatsapp,
    averageRating: averageRating,
    totalReviews: totalReviews,
    isVerified: isVerified,
    businessHours: businessHours,
    subscriptionStatus: subscriptionStatus,
    subscriptionEndDate: subscriptionEndDate != null
        ? DateTime.tryParse(subscriptionEndDate!)
        : null,
  );
}

class AvailabilityModel {
  final String? id;
  final String businessProfileId;
  final int dayOfWeek;
  final String startTime;
  final String endTime;
  final bool isAvailable;

  const AvailabilityModel({
    this.id,
    required this.businessProfileId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.isAvailable,
  });

  factory AvailabilityModel.fromJson(Map<String, dynamic> j) =>
      AvailabilityModel(
        id:                j['id']?.toString(),
        businessProfileId: j['business_profile_id'].toString(),
        dayOfWeek:         j['day_of_week'] as int,
        startTime:         j['start_time'] as String,
        endTime:           j['end_time'] as String,
        isAvailable:       j['is_available'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'day_of_week':  dayOfWeek,
    'start_time':   startTime,
    'end_time':     endTime,
    'is_available': isAvailable,
  };

  ServiceAvailability toEntity() => ServiceAvailability(
    id:                id,
    businessProfileId: businessProfileId,
    dayOfWeek:         dayOfWeek,
    startTime:         startTime,
    endTime:           endTime,
    isAvailable:       isAvailable,
  );
}

class StaffModel {
  final String id;
  final String businessProfileId;
  final String name;
  final String? email;
  final String? phone;
  final List<String> specialties;
  final bool isActive;

  const StaffModel({
    required this.id,
    required this.businessProfileId,
    required this.name,
    this.email,
    this.phone,
    required this.specialties,
    required this.isActive,
  });

  factory StaffModel.fromJson(Map<String, dynamic> j) => StaffModel(
    id:                j['id'].toString(),
    businessProfileId: j['business_profile_id'].toString(),
    name:              j['name'] as String,
    email:             j['email'] as String?,
    phone:             j['phone'] as String?,
    specialties: (j['specialties'] as List? ?? [])
        .map((e) => e.toString())
        .toList(),
    isActive: j['is_active'] as bool? ?? true,
  );

  StaffMember toEntity() => StaffMember(
    id:                id,
    businessProfileId: businessProfileId,
    name:              name,
    email:             email,
    phone:             phone,
    specialties:       specialties,
    isActive:          isActive,
  );
}

class AnalyticsModel {
  final double totalRevenueThisMonth;
  final double totalRevenueLastMonth;
  final int totalAppointmentsThisMonth;
  final int totalOrdersThisMonth;
  final int newCustomersThisMonth;
  final double averageRating;
  final List<Map<String, dynamic>> revenueByDay;
  final List<Map<String, dynamic>> popularServices;

  const AnalyticsModel({
    required this.totalRevenueThisMonth,
    required this.totalRevenueLastMonth,
    required this.totalAppointmentsThisMonth,
    required this.totalOrdersThisMonth,
    required this.newCustomersThisMonth,
    required this.averageRating,
    required this.revenueByDay,
    required this.popularServices,
  });

  factory AnalyticsModel.fromJson(Map<String, dynamic> j) => AnalyticsModel(
    totalRevenueThisMonth:
    (j['total_revenue_this_month'] as num?)?.toDouble() ?? 0,
    totalRevenueLastMonth:
    (j['total_revenue_last_month'] as num?)?.toDouble() ?? 0,
    totalAppointmentsThisMonth:
    j['total_appointments_this_month'] as int? ?? 0,
    totalOrdersThisMonth:
    j['total_orders_this_month'] as int? ?? 0,
    newCustomersThisMonth:
    j['new_customers_this_month'] as int? ?? 0,
    averageRating:
    (j['average_rating'] as num?)?.toDouble() ?? 0,
    revenueByDay: (j['revenue_by_day'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList(),
    popularServices: (j['popular_services'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList(),
  );

  AnalyticsSummary toEntity() => AnalyticsSummary(
    totalRevenueThisMonth:      totalRevenueThisMonth,
    totalRevenueLastMonth:      totalRevenueLastMonth,
    totalAppointmentsThisMonth: totalAppointmentsThisMonth,
    totalOrdersThisMonth:       totalOrdersThisMonth,
    newCustomersThisMonth:      newCustomersThisMonth,
    averageRating:              averageRating,
    revenueByDay: revenueByDay
        .map((e) => RevenueDataPoint(
      date:   DateTime.parse(e['date'] as String),
      amount: (e['amount'] as num).toDouble(),
    ))
        .toList(),
    popularServices: popularServices
        .map((e) => PopularService(
      serviceId:    e['service_id'].toString(),
      serviceName:  e['service_name'] as String,
      bookingCount: e['booking_count'] as int,
      revenue:      (e['revenue'] as num).toDouble(),
    ))
        .toList(),
  );
}