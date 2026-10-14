enum ListingType { service, product }

class Listing {
  const Listing({
    required this.id,
    required this.type,
    required this.title,
    this.description,
    this.images = const [],
    this.categoryId,
    this.categoryName,
    this.priceMin,
    this.priceMax,
    this.price,
    this.discountedPrice,
    this.durationMinutes,
    this.isHomeService = false,
    this.isActive = true,
    this.isBoosted = false,
    this.stockQuantity,
    this.brand,
    this.businessId,
    this.businessName,
    this.businessType,
    this.rating = 0,
    this.reviewCount = 0,
    this.verified = false,
    this.locations = const [],
    this.openToday,
    this.todayHours,
    this.weeklyHours,
    this.createdAt,
  });

  final String id;
  final ListingType type;
  final String title;
  final String? description;
  final List<String> images;
  final String? categoryId;
  final String? categoryName;

  // Services
  final double? priceMin;
  final double? priceMax;
  final int? durationMinutes;
  final bool isHomeService;

  // Products
  final double? price;
  final double? discountedPrice;
  final int? stockQuantity;
  final String? brand;

  final bool isActive;
  final bool isBoosted;

  // Business
  final String? businessId;
  final String? businessName;
  final String? businessType;
  final double rating;
  final int reviewCount;
  final bool verified;
  final List<String> locations;
  final bool? openToday;
  final String? todayHours;
  final String? weeklyHours;

  final DateTime? createdAt;

  bool get isService => type == ListingType.service;
  bool get isProduct => type == ListingType.product;

  bool get hasDiscount =>
      isProduct &&
      discountedPrice != null &&
      price != null &&
      discountedPrice! < price!;

  double? get effectivePrice =>
      isProduct ? (hasDiscount ? discountedPrice : price) : priceMin;

  bool get inStock => (stockQuantity ?? 0) > 0;

  String get priceLabel {
    if (isProduct) {
      final p = effectivePrice;
      return p == null ? 'Price on request' : _money(p);
    }
    if (priceMin == null) return 'Price on request';
    if (priceMax != null && priceMax != priceMin) {
      return '${_money(priceMin!)} – ${_money(priceMax!)}';
    }
    return _money(priceMin!);
  }

  String? get originalPriceLabel =>
      hasDiscount && price != null ? _money(price!) : null;

  String? get primaryLocation => locations.isEmpty ? null : locations.first;


  factory Listing.fromService(Map<String, dynamic> j) {
    final biz = _biz(j['business_profile']);
    return Listing(
      id: j['id'].toString(),
      type: ListingType.service,
      title: (j['name'] ?? '').toString(),
      description: j['description'] as String?,
      images: _strings(j['images']),
      categoryId: (j['category_id'] ?? _cat(j)?['id'])?.toString(),
      categoryName: _cat(j)?['name'] as String?,
      priceMin: _d(j['price_min']),
      priceMax: _d(j['price_max']),
      durationMinutes: _i(j['duration_minutes']),
      isHomeService: j['is_home_service'] == true || j['is_home_service'] == 1,
      isActive: j['is_active'] == null ? true : (j['is_active'] == true || j['is_active'] == 1),
      isBoosted: j['is_boosted'] == true || j['is_boosted'] == 1 || j['is_boosted'] == '1',
      businessId: (j['business_profile_id'] ?? biz.id)?.toString(),
      businessName: biz.name,
      businessType: biz.type,
      rating: biz.rating,
      reviewCount: biz.reviews,
      verified: biz.verified,
      locations: biz.locations,
      openToday: biz.openToday,
      todayHours: biz.todayHours,
      weeklyHours: biz.weeklyHours,
      createdAt: DateTime.tryParse((j['created_at'] ?? '').toString()),
    );
  }

  factory Listing.fromProduct(Map<String, dynamic> j) {
    final biz = _biz(j['business_profile']);
    return Listing(
      id: j['id'].toString(),
      type: ListingType.product,
      title: (j['name'] ?? '').toString(),
      description: j['description'] as String?,
      images: _strings(j['images']),
      categoryId: (j['category_id'] ?? _cat(j)?['id'])?.toString(),
      categoryName: _cat(j)?['name'] as String?,
      price: _d(j['price']),
      discountedPrice: _d(j['discounted_price']),
      stockQuantity: _i(j['stock_quantity']),
      brand: j['brand'] as String?,
      isActive: j['is_active'] == null ? true : (j['is_active'] == true || j['is_active'] == 1),
      isBoosted: j['is_boosted'] == true || j['is_boosted'] == 1 || j['is_boosted'] == '1',
      businessId: (j['business_profile_id'] ?? biz.id)?.toString(),
      businessName: biz.name,
      businessType: biz.type,
      rating: biz.rating,
      reviewCount: biz.reviews,
      verified: biz.verified,
      locations: biz.locations,
      openToday: biz.openToday,
      todayHours: biz.todayHours,
      weeklyHours: biz.weeklyHours,
      createdAt: DateTime.tryParse((j['created_at'] ?? '').toString()),
    );
  }


  static String _money(double v) =>
      'KSh ${v.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',')}';

  static double? _d(dynamic v) => v == null
      ? null
      : (v is num ? v.toDouble() : double.tryParse(v.toString()));

  static int? _i(dynamic v) =>
      v == null ? null : (v is num ? v.toInt() : int.tryParse(v.toString()));

  static List<String> _strings(dynamic v) =>
      v is List ? v.map((e) => e.toString()).toList() : const [];

  static Map<String, dynamic>? _cat(Map<String, dynamic> j) {
    final c = j['category'];
    return c is Map ? Map<String, dynamic>.from(c) : null;
  }

  static _Biz _biz(dynamic raw) {
    if (raw is! Map) return const _Biz();
    final b = Map<String, dynamic>.from(raw);

    final locs = <String>[];
    final rawLocs = b['locations'];
    if (rawLocs is List) {
      for (final l in rawLocs) {
        if (l is! Map) continue;
        if (l['is_active'] == false || l['is_active'] == 0) continue;
        final full = l['full_address'];
        if (full is String && full.trim().isNotEmpty) {
          locs.add(full.trim());
          continue;
        }
        final parts = [l['address'], l['city'], l['county']]
            .where((e) => e != null && e.toString().trim().isNotEmpty)
            .map((e) => e.toString().trim())
            .toList();
        if (parts.isNotEmpty) locs.add(parts.join(', '));
      }
    }

    return _Biz(
      id: b['id']?.toString(),
      name: b['business_name'] as String?,
      type: b['business_type'] as String?,
      rating: _d(b['average_rating']) ?? 0,
      reviews: _i(b['total_reviews']) ?? 0,
      verified: b['is_verified'] == true || b['is_verified'] == 1,
      locations: locs,
      openToday: b['open_today'] is bool ? b['open_today'] as bool : null,
      todayHours: b['today_hours'] as String?,
      weeklyHours: b['weekly_hours'] as String?,
    );
  }
}

class _Biz {
  const _Biz({
    this.id,
    this.name,
    this.type,
    this.rating = 0,
    this.reviews = 0,
    this.verified = false,
    this.locations = const [],
    this.openToday,
    this.todayHours,
    this.weeklyHours,
  });

  final String? id;
  final String? name;
  final String? type;
  final double rating;
  final int reviews;
  final bool verified;
  final List<String> locations;
  final bool? openToday;
  final String? todayHours;
  final String? weeklyHours;
}
