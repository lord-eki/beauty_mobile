/// The provider's own business profile — editable from the dashboard.
class BusinessProfile {
  final String id;
  final String userId;
  final String businessName;
  final String businessType;   // 'services' | 'products' | 'both'
  final String? description;
  final String? website;
  final String? instagram;
  final String? facebook;
  final String? whatsapp;
  final double averageRating;
  final int totalReviews;
  final bool isVerified;
  final Map<String, dynamic>? businessHours; // from Laravel JSON column
  final String? subscriptionStatus;          // 'active' | 'expired' | 'pending'
  final DateTime? subscriptionEndDate;

  const BusinessProfile({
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

  bool get hasActiveSubscription => subscriptionStatus == 'active';

  bool get isSubscriptionExpiringSoon {
    if (subscriptionEndDate == null) return false;
    return subscriptionEndDate!.difference(DateTime.now()).inDays <= 7;
  }
}

/// A single staff member that can be assigned to appointments.
class StaffMember {
  final String id;
  final String businessProfileId;
  final String name;
  final String? email;
  final String? phone;
  final List<String> specialties; // list of service IDs
  final bool isActive;

  const StaffMember({
    required this.id,
    required this.businessProfileId,
    required this.name,
    this.email,
    this.phone,
    required this.specialties,
    required this.isActive,
  });
}

/// One availability slot for a specific day of the week.
class ServiceAvailability {
  final String? id;
  final String businessProfileId;
  final int dayOfWeek; // 0=Sunday … 6=Saturday
  final String startTime; // "09:00"
  final String endTime;   // "17:00"
  final bool isAvailable;

  const ServiceAvailability({
    this.id,
    required this.businessProfileId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.isAvailable,
  });

  static const dayNames = [
    'Sunday','Monday','Tuesday','Wednesday','Thursday','Friday','Saturday',
  ];

  String get dayName => dayNames[dayOfWeek];
}

/// Aggregated analytics data for the dashboard.
class AnalyticsSummary {
  final double totalRevenueThisMonth;
  final double totalRevenueLastMonth;
  final int totalAppointmentsThisMonth;
  final int totalOrdersThisMonth;
  final int newCustomersThisMonth;
  final double averageRating;
  final List<RevenueDataPoint> revenueByDay;
  final List<PopularService> popularServices;

  const AnalyticsSummary({
    required this.totalRevenueThisMonth,
    required this.totalRevenueLastMonth,
    required this.totalAppointmentsThisMonth,
    required this.totalOrdersThisMonth,
    required this.newCustomersThisMonth,
    required this.averageRating,
    required this.revenueByDay,
    required this.popularServices,
  });

  double get revenueGrowthPercent {
    if (totalRevenueLastMonth == 0) return 0;
    return ((totalRevenueThisMonth - totalRevenueLastMonth) /
        totalRevenueLastMonth) *
        100;
  }
}

class RevenueDataPoint {
  final DateTime date;
  final double amount;
  const RevenueDataPoint({required this.date, required this.amount});
}

class PopularService {
  final String serviceId;
  final String serviceName;
  final int bookingCount;
  final double revenue;
  const PopularService({
    required this.serviceId,
    required this.serviceName,
    required this.bookingCount,
    required this.revenue,
  });
}