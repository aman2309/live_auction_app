import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  const Failure({required this.message});
  @override
  List<Object> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure({String message = 'Server error occurred'}) : super(message: message);
}

class AuthFailure extends Failure {
  const AuthFailure({String message = 'Authentication failed', String? code})
      : super(message: message);
}

class NetworkFailure extends Failure {
  const NetworkFailure({String message = 'No internet connection'}) : super(message: message);
}

class CacheFailure extends Failure {
  const CacheFailure({String message = 'Cache error occurred'}) : super(message: message);
}

class StorageFailure extends Failure {
  const StorageFailure({String message = 'Storage error occurred'}) : super(message: message);
}

class ValidationFailure extends Failure {
  const ValidationFailure({String message = 'Validation failed'}) : super(message: message);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure({String message = 'Resource not found'}) : super(message: message);
}

class PermissionFailure extends Failure {
  const PermissionFailure({String message = 'Permission denied'}) : super(message: message);
}

class BidFailure extends Failure {
  const BidFailure({String message = 'Bid failed'}) : super(message: message);
}
