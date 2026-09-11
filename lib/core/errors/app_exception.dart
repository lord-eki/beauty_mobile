import 'package:dio/dio.dart';
import 'failures.dart';

class AppException implements Exception {
  final Failure failure;
  const AppException(this.failure);

  factory AppException.fromDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return AppException(TimeoutFailure());
      case DioExceptionType.connectionError:
        return  AppException(NetworkFailure());
      case DioExceptionType.badResponse:
        return AppException(_fromStatusCode(e.response));
      case DioExceptionType.cancel:
        return AppException(UnknownFailure('Request was cancelled.'));
      default:
        return AppException(UnknownFailure());
    }
  }

  static Failure _fromStatusCode(Response? response) {
    final code = response?.statusCode;
    final data = response?.data;
    final msg = data is Map ? data['message'] as String? : null;

    if (code == null) {
      return UnknownFailure(msg ?? 'No response from server.');
    }

    return switch (code) {
      401 => msg != null ? UnauthorizedFailure(msg) : UnauthorizedFailure(),
      402 => SubscriptionRequiredFailure(
        msg ?? 'An active subscription is required.',
      ),
      403 => msg != null ? ForbiddenFailure(msg) : ForbiddenFailure(),
      404 => NotFoundFailure(
        msg ?? 'The requested resource was not found.',
      ),
      422 => ValidationFailure(
        _parseValidationErrors(data),
        msg ?? 'Validation failed.',
      ),
      >= 500 => ServerFailure(
        msg ?? 'Server error.',
      ),
      _ => UnknownFailure(
        msg ?? 'Unexpected error ($code).',
      ),
    };
  }

  static Map<String, List<String>> _parseValidationErrors(dynamic data) {
    if (data is! Map) return {};
    final raw = data['errors'];
    if (raw is! Map) return {};
    return raw.map((key, value) => MapEntry(
      key.toString(),
      (value as List).map((e) => e.toString()).toList(),
    ));
  }

  @override
  String toString() => 'AppException(${failure.message})';
}