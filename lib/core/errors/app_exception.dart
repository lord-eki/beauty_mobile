import 'package:dio/dio.dart';
import 'failures.dart';


class AppException implements Exception{
   final Failure failure;
  const AppException(this.failure);

  factory AppException.fromDioError(DioException e){
      switch(e.type){
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return  AppException(TimeoutFailure());
        case DioExceptionType.connectionError:
          return AppException(NetworkFailure());
        case DioExceptionType.badResponse:
          return AppException(_fromStatusCode(e.response));
        case DioExceptionType.cancel:
          return AppException(UnknownFailure('Request was cancelled'));
        default:
          return AppException(UnknownFailure());
      }
  }

   static Failure _fromStatusCode(Response? response) {
     final statusCode = response?.statusCode;
     final data = response?.data;

     return switch (statusCode) {
       401 =>  UnauthorizedFailure(),
       403 =>  ForbiddenFailure(),
       404 =>  NotFoundFailure(),
       422 => ValidationFailure(
         data?['message'] ?? 'Validation failed.',
       ),
       _ => UnknownFailure(data?['message'] ?? 'Unexpected error ($statusCode).'),
     };
   }



   @override
   String toString() => 'AppException(${failure.message})';
}