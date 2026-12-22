/// Base type for domain and data layer failures in the target architecture.
abstract class Failure {
  const Failure({required this.message});

  final String message;

  @override
  String toString() => '$runtimeType(message: $message)';
}

class ValidationFailure extends Failure {
  const ValidationFailure({required super.message});
}

class NetworkFailure extends Failure {
  const NetworkFailure({required super.message});
}

class AuthFailure extends Failure {
  const AuthFailure({required super.message});
}

class ServerFailure extends Failure {
  const ServerFailure({required super.message});
}

class UnknownFailure extends Failure {
  const UnknownFailure({required super.message});
}
