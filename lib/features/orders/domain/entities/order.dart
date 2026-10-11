enum OrderStatus {
  pending,
  confirmed,
  processing,
  shipped,
  delivered,
  cancelled,
  refunded,
}

enum OrderPaymentStatus { pending, paid, failed, refunded }
enum DeliveryType { pickup, delivery }

extension OrderStatusX on OrderStatus {
  String get label => switch (this) {
    OrderStatus.pending    => 'Pending',
    OrderStatus.confirmed  => 'Confirmed',
    OrderStatus.processing => 'Processing',
    OrderStatus.shipped    => 'Shipped',
    OrderStatus.delivered  => 'Delivered',
    OrderStatus.cancelled  => 'Cancelled',
    OrderStatus.refunded   => 'Refunded',
  };

  bool get isActive =>
      this == OrderStatus.pending    ||
          this == OrderStatus.confirmed  ||
          this == OrderStatus.processing ||
          this == OrderStatus.shipped;

  int get timelineStep => switch (this) {
    OrderStatus.pending    => 0,
    OrderStatus.confirmed  => 1,
    OrderStatus.processing => 2,
    OrderStatus.shipped    => 3,
    OrderStatus.delivered  => 4,
    _                      => -1,
  };
}

class OrderItem {
  final String id;
  final String productId;
  final String productName;
  final String? thumbnailUrl;
  final int quantity;
  final double unitPrice;
  final double discountAmount;
  final double totalPrice;

  const OrderItem({
    required this.id,
    required this.productId,
    required this.productName,
    this.thumbnailUrl,
    required this.quantity,
    required this.unitPrice,
    required this.discountAmount,
    required this.totalPrice,
  });
}

class Order {
  final String id;
  final String customerId;
  final String businessProfileId;
  final String businessName;
  final String orderNumber;
  final double subtotal;
  final double discountAmount;
  final double taxAmount;
  final double deliveryFee;
  final double totalAmount;
  final OrderStatus status;
  final OrderPaymentStatus paymentStatus;
  final String? paymentMethod;
  final String? paymentReference;   
  final String? customerName;       
  final String? customerPhone;
  final DeliveryType deliveryType;
  final Map<String, dynamic>? deliveryAddress;
  final String? notes;
  final DateTime? estimatedDelivery;
  final DateTime? deliveredAt;
  final DateTime createdAt;
  final List<OrderItem> items;

  const Order({
    required this.id,
    required this.customerId,
    required this.businessProfileId,
    required this.businessName,
    required this.orderNumber,
    required this.subtotal,
    required this.discountAmount,
    required this.taxAmount,
    required this.deliveryFee,
    required this.totalAmount,
    required this.status,
    required this.paymentStatus,
    this.paymentMethod,
    this.paymentReference,
    this.customerName,
    this.customerPhone,
    required this.deliveryType,
    this.deliveryAddress,
    this.notes,
    this.estimatedDelivery,
    this.deliveredAt,
    required this.createdAt,
    required this.items,
  });

  bool get isPaid => paymentStatus == OrderPaymentStatus.paid;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Order && other.id == id);

  @override
  int get hashCode => id.hashCode;
}

String paymentMethodLabel(String? m) => switch (m) {
  'cash'          => 'Cash',
  'mpesa'         => 'M-Pesa',
  'bank_transfer' => 'Bank transfer',
  'other'         => 'Other',
  _               => 'Pay on delivery',
};