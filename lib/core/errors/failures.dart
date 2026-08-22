sealed class Failure {
  late final String message;
   Failure(this.message);

   @override
  String toString() => message;
}

class UnauthorizedFailure extends Failure {
   UnauthorizedFailure([super.message = 'Session expired. Please login again']);
}

class ForbiddenFailure extends Failure {
  ForbiddenFailure([super.message = 'You do not have permission to do that']);
}

class NotFoundFailure extends Failure{
  NotFoundFailure([super.message = 'The requested resource was not found']);
}

class ValidationFailure extends Failure{
  final Map<String,List<String>> errors ;

  ValidationFailure(this.errors, [super.message ='Please fix the errors below']);

}

class ServerFailure extends Failure{
  ServerFailure([super.message = 'Something went wrong on our end.Try again shortly']);
}

class NetworkFailure extends Failure{
  NetworkFailure([super.message = 'No internet connection.Check your network and try']);
}

class TimeoutFailure extends Failure{
  TimeoutFailure([super.message = 'Request timed out.Try again']);
}

class CacheFailure extends Failure{
  CacheFailure([super.message = 'Failed to read local data']);
}

class SubscriptionRequiredFailure extends Failure {
   SubscriptionRequiredFailure([
    super.message = 'An active subscription is required to access this feature.',
  ]);
}


class UnknownFailure extends Failure{
  UnknownFailure([super.message = 'An unexpected error occurred']);
}