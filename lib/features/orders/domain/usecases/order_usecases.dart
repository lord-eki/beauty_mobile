import '../entities/cart_item.dart';
import '../entities/order.dart';
import '../repositories/i_order_repository.dart';
import '../../../../core/errors/failures.dart';

// Cart use cases — synchronous, local only

class AddToCartUseCase {
  const AddToCartUseCase(this._repo);
  final ICartRepository _repo;
  void call(CartItem item) => _repo.addItem(item);
}

class RemoveFromCartUseCase {
  const RemoveFromCartUseCase(this._repo);
  final ICartRepository _repo;
  void call(String productId) => _repo.removeItem(productId);
}

class UpdateCartQuantityUseCase {
  const UpdateCartQuantityUseCase(this._repo);
  final ICartRepository _repo;
  void call(String productId, int quantity) =>
      _repo.updateQuantity(productId, quantity);
}

class ClearCartUseCase {
  const ClearCartUseCase(this._repo);
  final ICartRepository _repo;
  void call() => _repo.clearCart();
}

// Order use cases — async, hits API

class PlaceOrderUseCase {
  const PlaceOrderUseCase(this._repo);
  final IOrderRepository _repo;
  Future<({Order? order, Failure? failure})> call({
    required List<CartItem> items,
    required String businessProfileId,
    required DeliveryType deliveryType,
    Map<String, dynamic>? deliveryAddress,
    String? notes,
    String? promoCode,
  }) =>
      _repo.placeOrder(
        items:             items,
        businessProfileId: businessProfileId,
        deliveryType:      deliveryType,
        deliveryAddress:   deliveryAddress,
        notes:             notes,
        promoCode:         promoCode,
      );
}

class InitiateMpesaPaymentUseCase {
  const InitiateMpesaPaymentUseCase(this._repo);
  final IOrderRepository _repo;
  Future<({bool? success, String? checkoutRequestId, Failure? failure})> call({
    required String orderId,
    required double amount,
    required String phone,
  }) =>
      _repo.initiateMpesaPayment(
          orderId: orderId, amount: amount, phone: phone);
}

class GetOrderDetailUseCase {
  const GetOrderDetailUseCase(this._repo);
  final IOrderRepository _repo;
  Future<({Order? order, Failure? failure})> call(String orderId) =>
      _repo.getOrderDetail(orderId);
}

class GetMyOrdersUseCase {
  const GetMyOrdersUseCase(this._repo);
  final IOrderRepository _repo;
  Future<({List<Order>? orders, Failure? failure})> call() =>
      _repo.getMyOrders();
}

class GetBusinessOrdersUseCase {
  const GetBusinessOrdersUseCase(this._repo);
  final IOrderRepository _repo;
  Future<({List<Order>? orders, Failure? failure})> call() =>
      _repo.getBusinessOrders();
}

class FulfillOrderUseCase {
  const FulfillOrderUseCase(this._repo);
  final IOrderRepository _repo;
  Future<({Order? order, Failure? failure})> call(String orderId) =>
      _repo.fulfillOrder(orderId);
}