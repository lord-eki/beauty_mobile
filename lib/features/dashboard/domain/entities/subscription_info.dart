import '../../../../core/constants/app_constants.dart';

class SubscriptionInfo {
  const SubscriptionInfo({
    required this.hasSubscription,
    required this.freeLimit,
    required this.used,
    required this.canAdd,
    required this.monthlyPrice,
    this.remaining,
    this.planName = 'Basic',
  });

  final bool hasSubscription;
  final int freeLimit;
  final int used;
  final int? remaining; 
  final bool canAdd;
  final double monthlyPrice;
  final String planName;

  bool get unlimited => hasSubscription;

  factory SubscriptionInfo.fromJson(Map<String, dynamic> j) {
    final q = j['listing_quota'] is Map
        ? Map<String, dynamic>.from(j['listing_quota'] as Map)
        : <String, dynamic>{};
    final plan = j['plan'] is Map
        ? Map<String, dynamic>.from(j['plan'] as Map)
        : <String, dynamic>{};

    final has = j['has_subscription'] == true;
    return SubscriptionInfo(
      hasSubscription: has,
      freeLimit: (q['free_limit'] as num?)?.toInt() ?? 0,
      used: (q['used'] as num?)?.toInt() ?? 0,
      remaining: (q['remaining'] as num?)?.toInt(),
      canAdd: q['can_add'] == null ? true : q['can_add'] == true,
      monthlyPrice: (plan['monthly'] as num?)?.toDouble() ??
          AppConstants.monthlyPlanAmountKes,
      planName: (plan['name'] as String?) ?? 'Basic',
    );
  }
}