import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';
import '../errors/app_exception.dart';
import '../errors/failures.dart';


Dio createDio(FlutterSecureStorage secureStorage) {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConstants.apiBaseUrl,
      connectTimeout: AppConstants.connectTimeout,
      receiveTimeout: AppConstants.receiveTimeout,
      sendTimeout: AppConstants.sendTimeout,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  dio.interceptors.addAll([
    AuthInterceptor(dio, secureStorage),
    _LoggingInterceptor(),
  ]);

  return dio;
}



class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor(this._dio, this._storage);

  final Dio _dio;
  final FlutterSecureStorage _storage;

  late final Dio _refreshDio = Dio(
    BaseOptions(
      baseUrl: AppConstants.apiBaseUrl,
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
    ),
  );

  @override
  Future<void> onRequest(
      RequestOptions options,
      RequestInterceptorHandler handler,
      ) async {
    final token = await _storage.read(key: AppConstants.keyAccessToken);
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
      DioException err,
      ErrorInterceptorHandler handler,
      ) async {
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    try {
      final refreshToken = await _storage.read(key: AppConstants.keyRefreshToken);
      if (refreshToken == null) {
        return handler.reject(_unauthorizedError(err.requestOptions));
      }

      final response = await _refreshDio.post(
        '/auth/refresh',
        data: {'refresh_token': refreshToken},
      );

      final newAccessToken  = response.data['data']['access_token'] as String;
      final newRefreshToken = response.data['data']['refresh_token'] as String;

      await _storage.write(key: AppConstants.keyAccessToken,  value: newAccessToken);
      await _storage.write(key: AppConstants.keyRefreshToken, value: newRefreshToken);

      final retryOptions = err.requestOptions
        ..headers['Authorization'] = 'Bearer $newAccessToken';
      final retryResponse = await _dio.fetch(retryOptions);
      return handler.resolve(retryResponse);

    } on DioException {
      await _storage.deleteAll();
      return handler.reject(_unauthorizedError(err.requestOptions));
    }
  }

  DioException _unauthorizedError(RequestOptions options) => DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(
      requestOptions: options,
      statusCode: 401,
      data: {'message': 'Session expired. Please log in again.'},
    ),
  );
}


class _LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    assert(() {
      // ignore: avoid_print
      print('→ ${options.method} ${options.path}');
      return true;
    }());
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    assert(() {
      if (kDebugMode) {
        print('← ${response.statusCode} ${response.requestOptions.path}');
      }
      return true;
    }());
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    assert(() {
      if (kDebugMode) {
        print('✗ ${err.response?.statusCode} ${err.requestOptions.path}: ${err.message}');
      }
      return true;
    }());
    handler.next(err);
  }
}



class ApiResponse<T> {
  final bool success;
  final T? data;
  final String message;
  final PaginationMeta? meta;

  const ApiResponse({
    required this.success,
    this.data,
    required this.message,
    this.meta,
  });

  factory ApiResponse.fromJson(
      Map<String, dynamic> json,
      T Function(dynamic)? fromData,
      ) {
    return ApiResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: fromData != null && json['data'] != null
          ? fromData(json['data'])
          : json['data'] as T?,
      meta: json['meta'] != null
          ? PaginationMeta.fromJson(json['meta'] as Map<String, dynamic>)
          : null,
    );
  }
}

class PaginationMeta {
  final int currentPage;
  final int perPage;
  final int total;
  final int totalPages;

  const PaginationMeta({
    required this.currentPage,
    required this.perPage,
    required this.total,
    required this.totalPages,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    final p = json['pagination'] as Map<String, dynamic>? ?? json;
    return PaginationMeta(
      currentPage: p['current_page'] as int? ?? 1,
      perPage:     p['per_page']     as int? ?? 15,
      total:       p['total']        as int? ?? 0,
      totalPages:  p['total_pages']  as int? ?? 1,
    );
  }

  bool get hasNextPage => currentPage < totalPages;
}



typedef ResultOf<T> = ({T? value, Failure? failure});

Future<ResultOf<T>> safeApiCall<T>(Future<T> Function() call) async {
  try {
    final result = await call();
    return (value: result, failure: null);
  } on DioException catch (e) {
    return (value: null, failure: AppException.fromDioError(e).failure);
  } catch (e) {
    return (value: null, failure: UnknownFailure(e.toString()));
  }
}