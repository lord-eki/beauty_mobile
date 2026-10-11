class Product {
  const Product({
    required this.id,
    required this.name,
    this.description,
    this.brand,
    required this.price,
    this.discountedPrice,
    required this.effectivePrice,
    required this.hasDiscount,
    required this.discountPercentage,
    required this.stockQuantity,
    this.sku,
    required this.images,
    required this.isActive,
    this.categoryId,
    this.categoryName,
    this.businessProfileId,
    this.businessName,
    this.specifications = const {},
    this.createdAt,
  });

  final String id;
  final String name;
  final String? description;
  final String? brand;
  final double price;
  final double? discountedPrice;
  final double effectivePrice;
  final bool hasDiscount;
  final int discountPercentage;
  final int stockQuantity;
  final String? sku;
  final List<String> images;
  final bool isActive;
  final String? categoryId;
  final String? categoryName;
  final String? businessProfileId;
  final String? businessName;
  final Map<String, String> specifications;
  final DateTime? createdAt;

  bool get inStock => stockQuantity > 0;

  factory Product.fromJson(Map<String, dynamic> json) {
    final category = json['category'];
    final business = json['business_profile'];
    return Product(
      id: json['id'].toString(),
      name: json['name'] as String,
      description: json['description'] as String?,
      brand: json['brand'] as String?,
      price: (json['price'] as num).toDouble(),
      discountedPrice: json['discounted_price'] != null
          ? (json['discounted_price'] as num).toDouble()
          : null,
      effectivePrice: (json['effective_price'] as num?)?.toDouble() ??
          (json['price'] as num).toDouble(),
      hasDiscount: json['has_discount'] as bool? ?? false,
      discountPercentage: json['discount_percentage'] as int? ?? 0,
      stockQuantity: json['stock_quantity'] as int? ?? 0,
      sku: json['sku'] as String?,
      images: (json['images'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
      isActive: json['is_active'] as bool? ?? true,
      categoryId: (json['category_id'] ?? (category is Map ? category['id'] : null))?.toString(),
      categoryName: category is Map ? category['name'] as String? : null,
      businessProfileId: business is Map ? business['id']?.toString() : null,
      businessName: business is Map ? business['business_name'] as String? : null,
      specifications: _parseSpecs(json['specifications']),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  /// `specifications` may arrive as {"Size": "50ml"} or as a list of
  /// {key/name, value} objects — normalise both to a simple map.
  static Map<String, String> _parseSpecs(dynamic raw) {
    if (raw is Map) {
      return raw.map((k, v) => MapEntry(k.toString(), v.toString()));
    }
    if (raw is List) {
      final out = <String, String>{};
      for (final e in raw) {
        if (e is Map) {
          final k = e['key'] ?? e['name'] ?? e['label'];
          final v = e['value'];
          if (k != null && v != null) out[k.toString()] = v.toString();
        }
      }
      return out;
    }
    return const {};
  }
}