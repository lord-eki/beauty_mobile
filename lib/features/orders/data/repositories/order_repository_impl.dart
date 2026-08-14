import 'package:hive_flutter/hive_flutter.dart';
import '../datasources/order_remote_datasource.dart';
import '../models/order_model.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/i_order_repository.dart';
import '../../../../core/errors/failures.dart';

// ── Cart repository ───────────────────────────────────────────────────────────
// The cart is stored in Hive so it survives app restarts.
// All operations are synchronous — no network, no async.

class CartRepositoryImpl implements ICartRepository {
  CartRepositoryImpl({required Box<dynamic> cartBox}) : _box = cartBox;
  final Box<dynamic> _box;

  static const _key = 'cart_items';

  @override
  List<CartItem> getCart() {
    final raw = _box.get(_key);
    if (raw == null) return [];
    try {
      return (raw as List)
          .map((e) => CartItem.fromHive(e as Map))
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  void addItem(CartItem item) {
    final current = getCart();
    final idx = current.indexWhere((i) => i.productId == item.productId);
    if (idx >= 0) {
      // Product already in cart — increment quantity
      current[idx] = current[idx].copyWith(
        quantity: current[idx].quantity + item.quantity,
      );
    } else {
      current.add(item);
    }
    _save(current);
  }

  @override
  void removeItem(String productId) {
    final current = getCart()
      ..removeWhere((i) => i.productId == productId);
    _save(current);
  }

  @override
  void updateQuantity(String productId, int quantity) {
    if (quantity <= 0) {
      removeItem(productId);
      return;
    }
    final current = getCart();
    final idx = current.indexWhere((i) => i.productId == productId);
    if (idx >= 0) {
      current[idx] = current[idx].copyWith(quantity: quantity);
      _save(current);
    }
  }

  @override
  void clearCart() => _box.delete(_key);

  void _save(List<CartItem> items) =>
      _box.put(_key, items.map((i) => i.toHive()).toList());
}

// ── Order repository ──────────────────────────────────────────────────────────

class OrderRepositoryImpl implements IOrderRepository {
  const OrderRepositoryImpl({required OrderRemoteDataSource remoteDataSource})
      : _remote = remoteDataSource;

  final OrderRemoteDataSource _remote;

  @override
  Future<({Order? order, Failure? failure})> placeOrder({
    required List<CartItem> items,
    required String businessProfileId,
    required DeliveryType deliveryType,
    Map<String, dynamic>? deliveryAddress,
    String? notes,
    String? promoCode,
  }) async {
    final result = await _remote.placeOrder(
      items:             items,
      businessProfileId: businessProfileId,
      deliveryType:      deliveryType,
      deliveryAddress:   deliveryAddress,
      notes:             notes,
      promoCode:         promoCode,
    );
    if (result.failure != null) return (order: null, failure: result.failure);
    return (order: result.order!.toEntity(), failure: null);
  }

  @override
  Future<({bool? success, String? checkoutRequestId, Failure? failure})>
  initiateMpesaPayment({
    required String orderId,
    required double amount,
    required String phone,
  }) async {
    final result = await _remote.initiateMpesaPayment(
      orderId: orderId,
      amount:  amount,
      phone:   phone,
    );
    return (
    success:           result.success,
    checkoutRequestId: result.checkoutRequestId,
    failure:           result.failure,
    );
  }

  @override
  Future<({Order? order, Failure? failure})> getOrderDetail(
      String orderId) async {
    final result = await _remote.getOrderDetail(orderId);
    if (result.failure != null) return (order: null, failure: result.failure);
    return (order: result.order!.toEntity(), failure: null);
  }

  @override
  Future<({List<Order>? orders, Failure? failure})> getMyOrders() async {
    final result = await _remote.getMyOrders();
    if (result.failure != null) return (orders: null, failure: result.failure);
    return (
    orders:  result.orders!.map((o) => o.toEntity()).toList(),
    failure: null,
    );
  }

  @override
  Future<({List<Order>? orders, Failure? failure})> getBusinessOrders() async {
    final result = await _remote.getBusinessOrders();
    if (result.failure != null) return (orders: null, failure: result.failure);
    return (
    orders:  result.orders!.map((o) => o.toEntity()).toList(),
    failure: null,
    );
  }

  @override
  Future<({Order? order, Failure? failure})> fulfillOrder(
      String orderId) async {
    final result = await _remote.fulfillOrder(orderId);
    if (result.failure != null) return (order: null, failure: result.failure);
    return (order: result.order!.toEntity(), failure: null);
  }
}