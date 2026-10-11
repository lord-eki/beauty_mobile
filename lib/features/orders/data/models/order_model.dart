import '../../domain/entities/order.dart';

class OrderItemModel {
  final String id;
  final String productId;
  final String productName;
  final String? thumbnailUrl;
  final int quantity;
  final double unitPrice;
  final double discountAmount;
  final double totalPrice;

  const OrderItemModel({
    required this.id,
    required this.productId,
    required this.productName,
    this.thumbnailUrl,
    required this.quantity,
    required this.unitPrice,
    required this.discountAmount,
    required this.totalPrice,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> j) => OrderItemModel(
    id:             j['id'].toString(),
    productId:      j['product_id'].toString(),
    productName:    j['product_name'] as String? ?? '',
    thumbnailUrl:   j['thumbnail_url'] as String?,
    quantity:       j['quantity'] as int,
    unitPrice:      (j['unit_price'] as num).toDouble(),
    discountAmount: (j['discount_amount'] as num?)?.toDouble() ?? 0,
    totalPrice:     (j['total_price'] as num).toDouble(),
  );

  OrderItem toEntity() => OrderItem(
    id:             id,
    productId:      productId,
    productName:    productName,
    thumbnailUrl:   thumbnailUrl,
    quantity:       quantity,
    unitPrice:      unitPrice,
    discountAmount: discountAmount,
    totalPrice:     totalPrice,
  );
}

class OrderModel {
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
  final String status;
  final String paymentStatus;
  final String? paymentMethod;
  final String? paymentReference;
  final String? customerName;
  final String? customerPhone;
  final String deliveryType;
  final Map<String, dynamic>? deliveryAddress;
  final String? notes;
  final String? estimatedDelivery;
  final String? deliveredAt;
  final String createdAt;
  final List<OrderItemModel> items;

  const OrderModel({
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

  factory OrderModel.fromJson(Map<String, dynamic> j) => OrderModel(
    id:                j['id'].toString(),
    customerId:        j['customer_id'].toString(),
    businessProfileId: j['business_profile_id'].toString(),
    businessName:      j['business_name'] as String? ?? '',
    orderNumber:       j['order_number'] as String,
    subtotal:          (j['subtotal'] as num).toDouble(),
    discountAmount:    (j['discount_amount'] as num?)?.toDouble() ?? 0,
    taxAmount:         (j['tax_amount'] as num?)?.toDouble() ?? 0,
    deliveryFee:       (j['delivery_fee'] as num?)?.toDouble() ?? 0,
    totalAmount:       (j['total_amount'] as num).toDouble(),
    status:            j['status'] as String,
    paymentStatus:     j['payment_status'] as String? ?? 'pending',
    paymentMethod:     j['payment_method'] as String?,
    paymentReference:  j['payment_reference'] as String?,
    customerName:      j['customer'] is Map ? (j['customer']['name'] as String?) : null,
    customerPhone:     j['customer'] is Map ? (j['customer']['phone'] as String?) : null,
    deliveryType:      j['delivery_type'] as String? ?? 'pickup',
    deliveryAddress:   j['delivery_address'] != null
        ? Map<String, dynamic>.from(j['delivery_address'] as Map)
        : null,
    notes:             j['notes'] as String?,
    estimatedDelivery: j['estimated_delivery'] as String?,
    deliveredAt:       j['delivered_at'] as String?,
    createdAt:         j['created_at'] as String,
    items: (j['items'] as List? ?? [])
        .map((e) => OrderItemModel.fromJson(
      Map<String, dynamic>.from(e as Map),
    ))
        .toList(),
  );

  Order toEntity() => Order(
    id:                id,
    customerId:        customerId,
    businessProfileId: businessProfileId,
    businessName:      businessName,
    orderNumber:       orderNumber,
    subtotal:          subtotal,
    discountAmount:    discountAmount,
    taxAmount:         taxAmount,
    deliveryFee:       deliveryFee,
    totalAmount:       totalAmount,
    status:            _parseStatus(status),
    paymentStatus:     _parsePayment(paymentStatus),
    paymentMethod:     paymentMethod,
    paymentReference:  paymentReference,
    customerName:      customerName,
    customerPhone:     customerPhone,
    deliveryType:      deliveryType == 'delivery'
        ? DeliveryType.delivery
        : DeliveryType.pickup,
    deliveryAddress:   deliveryAddress,
    notes:             notes,
    estimatedDelivery: estimatedDelivery != null
        ? DateTime.tryParse(estimatedDelivery!)
        : null,
    deliveredAt: deliveredAt != null
        ? DateTime.tryParse(deliveredAt!)
        : null,
    createdAt: DateTime.parse(createdAt),
    items:     items.map((i) => i.toEntity()).toList(),
  );

  static OrderStatus _parseStatus(String s) => switch (s) {
    'confirmed'  => OrderStatus.confirmed,
    'processing' => OrderStatus.processing,
    'shipped'    => OrderStatus.shipped,
    'delivered'  => OrderStatus.delivered,
    'cancelled'  => OrderStatus.cancelled,
    'refunded'   => OrderStatus.refunded,
    _            => OrderStatus.pending,
  };

  static OrderPaymentStatus _parsePayment(String s) => switch (s) {
    'paid'     => OrderPaymentStatus.paid,
    'failed'   => OrderPaymentStatus.failed,
    'refunded' => OrderPaymentStatus.refunded,
    _          => OrderPaymentStatus.pending,
  };
}