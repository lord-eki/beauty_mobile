import '../entities/cart_item.dart';
import '../entities/order.dart';
import '../../../../core/errors/failures.dart';

abstract class ICartRepository {
  List<CartItem> getCart();
  void addItem(CartItem item);
  void removeItem(String productId);
  void updateQuantity(String productId, int quantity);
  void clearCart();
}

abstract class IOrderRepository {
  /// POST /api/orders
  Future<({Order? order, Failure? failure})> placeOrder({
    required List<CartItem> items,
    required String businessProfileId,
    required DeliveryType deliveryType,
    Map<String, dynamic>? deliveryAddress,
    String? notes,
    String? promoCode,
  });

  /// POST /api/subscription/pay  — triggers M-Pesa STK push
  Future<({bool? success, String? checkoutRequestId, Failure? failure})>
  initiateMpesaPayment({
    required String orderId,
    required double amount,
    required String phone,
  });

  /// GET /api/orders/{id} — poll until payment_status = paid
  Future<({Order? order, Failure? failure})> getOrderDetail(String orderId);

  /// GET /api/orders
  Future<({List<Order>? orders, Failure? failure})> getMyOrders();

  /// GET /api/business/orders
  Future<({List<Order>? orders, Failure? failure})> getBusinessOrders();

  /// PUT /api/business/orders/{id}/fulfill
  Future<({Order? order, Failure? failure})> fulfillOrder(String orderId);
}