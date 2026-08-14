/// A single item in the local cart.
/// Cart lives on-device — never hits the API until checkout.
class CartItem {
  final String productId;
  final String businessProfileId;
  final String businessName;
  final String productName;
  final String? thumbnailUrl;
  final double price;           // unit price at time of adding
  final double? discountedPrice;
  final int quantity;
  final String? sku;

  const CartItem({
    required this.productId,
    required this.businessProfileId,
    required this.businessName,
    required this.productName,
    this.thumbnailUrl,
    required this.price,
    this.discountedPrice,
    required this.quantity,
    this.sku,
  });

  /// The price the customer actually pays per unit
  double get effectivePrice => discountedPrice ?? price;

  /// Line total
  double get total => effectivePrice * quantity;

  CartItem copyWith({int? quantity, double? discountedPrice}) {
    return CartItem(
      productId:         productId,
      businessProfileId: businessProfileId,
      businessName:      businessName,
      productName:       productName,
      thumbnailUrl:      thumbnailUrl,
      price:             price,
      discountedPrice:   discountedPrice ?? this.discountedPrice,
      quantity:          quantity        ?? this.quantity,
      sku:               sku,
    );
  }

  /// Hive serialisation — stored as plain Map, no adapter needed
  Map<String, dynamic> toHive() => {
    'product_id':          productId,
    'business_profile_id': businessProfileId,
    'business_name':       businessName,
    'product_name':        productName,
    'thumbnail_url':       thumbnailUrl,
    'price':               price,
    'discounted_price':    discountedPrice,
    'quantity':            quantity,
    'sku':                 sku,
  };

  factory CartItem.fromHive(Map<dynamic, dynamic> m) => CartItem(
    productId:         m['product_id'] as String,
    businessProfileId: m['business_profile_id'] as String,
    businessName:      m['business_name'] as String,
    productName:       m['product_name'] as String,
    thumbnailUrl:      m['thumbnail_url'] as String?,
    price:             (m['price'] as num).toDouble(),
    discountedPrice:   (m['discounted_price'] as num?)?.toDouble(),
    quantity:          m['quantity'] as int,
    sku:               m['sku'] as String?,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          (other is CartItem && other.productId == productId);

  @override
  int get hashCode => productId.hashCode;
}