import 'package:dio/dio.dart';
import '../models/order_model.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/entities/order.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failures.dart';

class OrderRemoteDataSource {
  const OrderRemoteDataSource(this._dio);
  final Dio _dio;

  // POST /api/orders
  Future<({OrderModel? order, Failure? failure})> placeOrder({
    required List<CartItem> items,
    required String businessProfileId,
    required DeliveryType deliveryType,
    Map<String, dynamic>? deliveryAddress,
    String? notes,
    String? promoCode,
  }) async {
    try {
      final res = await _dio.post('/orders', data: {
        'business_profile_id': businessProfileId,
        'payment_method': 'pay_on_delivery',
        'delivery_type': deliveryType == DeliveryType.delivery
            ? 'delivery'
            : 'pickup',
        'delivery_address': ?deliveryAddress,
        'notes': ?notes,
        'promo_code': ?promoCode,
        'items': items
            .map((i) => {
          'product_id': i.productId,
          'quantity':   i.quantity,
        })
            .toList(),
      });
      final data = res.data['data'] as Map<String, dynamic>;
      return (order: OrderModel.fromJson(data), failure: null);
    } on DioException catch (e) {
      return (order: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (order: null, failure: UnknownFailure(e.toString()));
    }
  }

  // POST /api/mpesa/stk-push  — triggers the STK push on customer's phone
  Future<({bool success, String? checkoutRequestId, Failure? failure})>
  initiateMpesaPayment({
    required String orderId,
    required double amount,
    required String phone,
  }) async {
    try {
      final normalised = _normalisePhone(phone);
      final res = await _dio.post('/mpesa/stk-push', data: {
        'order_id': orderId,
        'amount':   amount.toInt(),
        'phone':    normalised,
      });
      final data = res.data['data'] as Map<String, dynamic>?;
      return (
      success:           true,
      checkoutRequestId: data?['checkout_request_id'] as String?,
      failure:           null,
      );
    } on DioException catch (e) {
      return (
      success:           false,
      checkoutRequestId: null,
      failure:           AppException.fromDioError(e).failure,
      );
    } catch (e) {
      return (
      success:           false,
      checkoutRequestId: null,
      failure:           UnknownFailure(e.toString()),
      );
    }
  }

  // GET /api/orders/{id}  — used for polling after STK push
  Future<({OrderModel? order, Failure? failure})> getOrderDetail(
      String orderId) async {
    try {
      final res  = await _dio.get('/orders/$orderId');
      final data = res.data['data'] as Map<String, dynamic>;
      return (order: OrderModel.fromJson(data), failure: null);
    } on DioException catch (e) {
      return (order: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (order: null, failure: UnknownFailure(e.toString()));
    }
  }

  // GET /api/orders
  Future<({List<OrderModel>? orders, Failure? failure})>
  getMyOrders() async {
    try {
      final res  = await _dio.get('/orders');
      final list = res.data['data'] as List;
      return (
      orders: list
          .map((e) => OrderModel.fromJson(
        Map<String, dynamic>.from(e as Map),
      ))
          .toList(),
      failure: null,
      );
    } on DioException catch (e) {
      return (orders: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (orders: null, failure: UnknownFailure(e.toString()));
    }
  }

  // GET /api/business/orders
  Future<({List<OrderModel>? orders, Failure? failure})>
  getBusinessOrders() async {
    try {
      final res  = await _dio.get('/business/orders');
      final list = res.data['data'] as List;
      return (
      orders: list
          .map((e) => OrderModel.fromJson(
        Map<String, dynamic>.from(e as Map),
      ))
          .toList(),
      failure: null,
      );
    } on DioException catch (e) {
      return (orders: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (orders: null, failure: UnknownFailure(e.toString()));
    }
  }

  // PUT /api/business/orders/{id}/status
  Future<({OrderModel? order, Failure? failure})> updateOrderStatus(
      String orderId, String status) async {
    try {
      final res = await _dio
          .put('/business/orders/$orderId/status', data: {'status': status});
      return (
        order: OrderModel.fromJson(
            Map<String, dynamic>.from(res.data['data'] as Map)),
        failure: null,
      );
    } on DioException catch (e) {
      return (order: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (order: null, failure: UnknownFailure(e.toString()));
    }
  }

  // POST /api/business/orders/{id}/payment  — business records the payment
  Future<({OrderModel? order, Failure? failure})> recordOrderPayment({
    required String orderId,
    required String method,
    double? amount,
    String? reference,
  }) async {
    try {
      final res = await _dio.post('/business/orders/$orderId/payment', data: {
        'method': method,
        'amount': ?amount,
        'reference': ?reference,
      });
      return (
        order: OrderModel.fromJson(
            Map<String, dynamic>.from(res.data['data'] as Map)),
        failure: null,
      );
    } on DioException catch (e) {
      return (order: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (order: null, failure: UnknownFailure(e.toString()));
    }
  }

  // PUT /api/business/orders/{id}/fulfill  (legacy — not used any more)
  Future<({OrderModel? order, Failure? failure})> fulfillOrder(
      String orderId) async {
    try {
      final res  = await _dio.put('/business/orders/$orderId/fulfill');
      final data = res.data['data'] as Map<String, dynamic>;
      return (order: OrderModel.fromJson(data), failure: null);
    } on DioException catch (e) {
      return (order: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (order: null, failure: UnknownFailure(e.toString()));
    }
  }

  static String _normalisePhone(String phone) {
    final cleaned = phone.replaceAll(RegExp(r'[\s\-()]'), '');
    if (cleaned.startsWith('+254')) return cleaned.substring(1);
    if (cleaned.startsWith('254'))  return cleaned;
    if (cleaned.startsWith('0'))    return '254${cleaned.substring(1)}';
    return '254$cleaned';
  }
}