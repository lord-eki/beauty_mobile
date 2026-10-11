import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../data/datasources/order_remote_datasource.dart';
import '../../data/repositories/order_repository_impl.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/i_order_repository.dart';
import '../../domain/usecases/order_usecases.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failures.dart';
import '../../../../shared/providers/core_providers.dart';

// ── Dependency wiring ─────────────────────────────────────────────────────────

final _cartBoxProvider = Provider<Box<dynamic>>(
      (ref) => Hive.box(AppConstants.hiveBoxCart),
);

final cartRepositoryProvider = Provider<ICartRepository>(
      (ref) => CartRepositoryImpl(cartBox: ref.watch(_cartBoxProvider)),
);

final orderRemoteDsProvider = Provider<OrderRemoteDataSource>(
      (ref) => OrderRemoteDataSource(ref.watch(dioProvider)),
);

final orderRepositoryProvider = Provider<IOrderRepository>(
      (ref) => OrderRepositoryImpl(
      remoteDataSource: ref.watch(orderRemoteDsProvider)),
);

// Use cases
final addToCartUseCaseProvider = Provider<AddToCartUseCase>(
      (ref) => AddToCartUseCase(ref.watch(cartRepositoryProvider)),
);
final removeFromCartUseCaseProvider = Provider<RemoveFromCartUseCase>(
      (ref) => RemoveFromCartUseCase(ref.watch(cartRepositoryProvider)),
);
final updateCartQuantityUseCaseProvider = Provider<UpdateCartQuantityUseCase>(
      (ref) => UpdateCartQuantityUseCase(ref.watch(cartRepositoryProvider)),
);
final clearCartUseCaseProvider = Provider<ClearCartUseCase>(
      (ref) => ClearCartUseCase(ref.watch(cartRepositoryProvider)),
);
final placeOrderUseCaseProvider = Provider<PlaceOrderUseCase>(
      (ref) => PlaceOrderUseCase(ref.watch(orderRepositoryProvider)),
);
final initiateMpesaUseCaseProvider = Provider<InitiateMpesaPaymentUseCase>(
      (ref) => InitiateMpesaPaymentUseCase(ref.watch(orderRepositoryProvider)),
);
final getOrderDetailUseCaseProvider = Provider<GetOrderDetailUseCase>(
      (ref) => GetOrderDetailUseCase(ref.watch(orderRepositoryProvider)),
);
final getMyOrdersUseCaseProvider = Provider<GetMyOrdersUseCase>(
      (ref) => GetMyOrdersUseCase(ref.watch(orderRepositoryProvider)),
);
final getBusinessOrdersUseCaseProvider = Provider<GetBusinessOrdersUseCase>(
      (ref) => GetBusinessOrdersUseCase(ref.watch(orderRepositoryProvider)),
);
final fulfillOrderUseCaseProvider = Provider<FulfillOrderUseCase>(
      (ref) => FulfillOrderUseCase(ref.watch(orderRepositoryProvider)),
);

// ─────────────────────────────────────────────────────────────────────────────
// CART NOTIFIER
//
// The cart is 100% local — Hive-backed, survives app restarts.
// All methods are synchronous. The notifier loads from Hive in build()
// and keeps state in sync after every mutation.
// ─────────────────────────────────────────────────────────────────────────────

final cartProvider = NotifierProvider<CartNotifier, List<CartItem>>(
  CartNotifier.new,
);

class CartNotifier extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() {
    // Load persisted cart from Hive on startup
    return ref.read(cartRepositoryProvider).getCart();
  }

  void add(CartItem item) {
    ref.read(addToCartUseCaseProvider).call(item);
    state = ref.read(cartRepositoryProvider).getCart();
  }

  void remove(String productId) {
    ref.read(removeFromCartUseCaseProvider).call(productId);
    state = ref.read(cartRepositoryProvider).getCart();
  }

  void updateQuantity(String productId, int quantity) {
    ref.read(updateCartQuantityUseCaseProvider).call(productId, quantity);
    state = ref.read(cartRepositoryProvider).getCart();
  }

  void clear() {
    ref.read(clearCartUseCaseProvider).call();
    state = [];
  }

  // Convenience getters used by the cart screen
  double get subtotal =>
      state.fold(0, (sum, item) => sum + item.total);

  int get totalItems =>
      state.fold(0, (sum, item) => sum + item.quantity);

  bool containsProduct(String productId) =>
      state.any((i) => i.productId == productId);
}

// CHECKOUT STATE — drives the multi-step checkout + M-Pesa flow
//
// CHECKOUT STEPS:
// 1. User reviews cart → taps "Checkout"
// 2. CheckoutNotifier.placeOrder() → POST /api/orders → order created
// 3. CheckoutNotifier.initiatePayment() → POST /api/mpesa/stk-push
//    → STK push appears on user's phone
// 4. Polling starts: every 3 seconds, GET /api/orders/{id}
//    until payment_status == 'paid' (max 2 minutes = 40 polls)
// 5. On success → clear cart, emit CheckoutSuccess
// 6. On timeout → emit CheckoutFailed with timeout message

sealed class CheckoutState {}
class CheckoutIdle           extends CheckoutState {}
class CheckoutPlacingOrder   extends CheckoutState {}
class CheckoutAwaitingMpesa  extends CheckoutState {
  final String orderId;
  final int pollCount;
  CheckoutAwaitingMpesa(this.orderId, {this.pollCount = 0});
}
class CheckoutSuccess extends CheckoutState {
  final Order order;
  CheckoutSuccess(this.order);
}
class CheckoutFailed  extends CheckoutState {
  final Failure failure;
  CheckoutFailed(this.failure);
}

final checkoutProvider =
NotifierProvider<CheckoutNotifier, CheckoutState>(CheckoutNotifier.new);

class CheckoutNotifier extends Notifier<CheckoutState> {
  @override
  CheckoutState build() => CheckoutIdle();

  Timer? _pollTimer;
  static const _maxPolls = 40;
  static const _pollInterval = Duration(seconds: 3);

  void dispose() {
    _pollTimer?.cancel();
  }

  // Step 1: Place the order (creates it in the DB with status=pending)
  Future<void> placeOrder({
    required DeliveryType deliveryType,
    Map<String, dynamic>? deliveryAddress,
    String? notes,
    String? promoCode,
  }) async {
    final items = ref.read(cartProvider);
    if (items.isEmpty) return;

    // All items in cart must be from the same business
    final businessId = items.first.businessProfileId;

    state = CheckoutPlacingOrder();

    final result = await ref.read(placeOrderUseCaseProvider).call(
      items:             items,
      businessProfileId: businessId,
      deliveryType:      deliveryType,
      deliveryAddress:   deliveryAddress,
      notes:             notes,
      promoCode:         promoCode,
    );

    if (result.failure != null) {
      state = CheckoutFailed(result.failure!);
      return;
    }

    // Order placed — now trigger M-Pesa payment
    state = CheckoutAwaitingMpesa(result.order!.id);
  }

  // Step 2: Trigger STK push then start polling
  Future<void> initiatePayment({
    required String phone,
    required double amount,
  }) async {
    final current = state;
    if (current is! CheckoutAwaitingMpesa) return;

    final result = await ref.read(initiateMpesaUseCaseProvider).call(
      orderId: current.orderId,
      amount:  amount,
      phone:   phone,
    );

    if (result.failure != null) {
      state = CheckoutFailed(result.failure!);
      return;
    }

    // STK push sent — start polling for payment confirmation
    _startPolling(current.orderId);
  }

  void _startPolling(String orderId) {
    int polls = 0;
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(_pollInterval, (_) async {
      polls++;

      // Timeout after maxPolls
      if (polls > _maxPolls) {
        _pollTimer?.cancel();
        state = CheckoutFailed(
          UnknownFailure(
            'Payment confirmation timed out. '
                'If your money was deducted, contact support.',
          ),
        );
        return;
      }

      // Update poll count so UI can show progress
      state = CheckoutAwaitingMpesa(orderId, pollCount: polls);

      // Check order status
      final result =
      await ref.read(getOrderDetailUseCaseProvider).call(orderId);
      if (result.failure != null) return; // network blip — keep polling

      final order = result.order!;
      if (order.isPaid) {
        _pollTimer?.cancel();
        // Clear cart on successful payment
        ref.read(cartProvider.notifier).clear();
        // Invalidate orders list so it refreshes
        ref.invalidate(myOrdersProvider);
        state = CheckoutSuccess(order);
      }
      // Otherwise keep polling
    });
  }

  void reset() {
    _pollTimer?.cancel();
    state = CheckoutIdle();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// MY ORDERS
// ─────────────────────────────────────────────────────────────────────────────

final myOrdersProvider =
AsyncNotifierProvider<MyOrdersNotifier, List<Order>>(
  MyOrdersNotifier.new,
);

class MyOrdersNotifier extends AsyncNotifier<List<Order>> {
  @override
  Future<List<Order>> build() async {
    final result = await ref.read(getMyOrdersUseCaseProvider).call();
    if (result.failure != null) throw result.failure!;
    return result.orders!;
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final result = await ref.read(getMyOrdersUseCaseProvider).call();
      if (result.failure != null) throw result.failure!;
      return result.orders!;
    });
  }
}

// ── Single order detail (used by OrderDetailScreen / deep links) ──────────────
//
// Mirrors the businessDetailProvider family pattern in discovery_providers.dart:
// each orderId gets its own cached AsyncNotifier instance.

final orderDetailProvider =
AsyncNotifierProvider.family<OrderDetailNotifier, Order, String>(
      (arg) => OrderDetailNotifier(arg),
);

class OrderDetailNotifier extends AsyncNotifier<Order> {
  OrderDetailNotifier(this.orderId);
  final String orderId;

  @override
  Future<Order> build() async {
    final result = await ref.read(getOrderDetailUseCaseProvider).call(orderId);
    if (result.failure != null) throw result.failure!;
    return result.order!;
  }

  Future<void> retry() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(build);
  }
}

// ── Business orders ───────────────────────────────────────────────────────────

final businessOrdersProvider =
AsyncNotifierProvider<BusinessOrdersNotifier, List<Order>>(
  BusinessOrdersNotifier.new,
);

class BusinessOrdersNotifier extends AsyncNotifier<List<Order>> {
  @override
  Future<List<Order>> build() async {
    final result = await ref.read(getBusinessOrdersUseCaseProvider).call();
    if (result.failure != null) throw result.failure!;
    return result.orders!;
  }

  Future<Failure?> fulfill(String orderId) async {
    final result =
    await ref.read(fulfillOrderUseCaseProvider).call(orderId);
    if (result.failure != null) return result.failure;
    final current = state.value ?? [];
    state = AsyncData(
      current
          .map((o) => o.id == orderId ? result.order! : o)
          .toList(),
    );
    return null;
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final result = await ref.read(getBusinessOrdersUseCaseProvider).call();
      if (result.failure != null) throw result.failure!;
      return result.orders!;
    });
  }
}