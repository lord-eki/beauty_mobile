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
  final DateTime? createdAt;

  bool get inStock => stockQuantity > 0;

  factory Product.fromJson(Map<String, dynamic> json) {
    final category = json['category'];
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
      categoryId: category is Map ? category['id']?.toString() : null,
      categoryName: category is Map ? category['name'] as String? : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }
}