import 'package:equatable/equatable.dart';

/// Base failure class used in repository return types.
/// Repositories return [Either<Failure, T>].
abstract class Failure extends Equatable {
  const Failure({this.message = 'An unexpected error occurred.'});
  final String message;

  @override
  List<Object> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure({super.message = 'Server error. Please try again.'});
}

class AuthFailure extends Failure {
  const AuthFailure({super.message = 'Authentication failed.'});
}

class CacheFailure extends Failure {
  const CacheFailure({super.message = 'Local storage error.'});
}

class NetworkFailure extends Failure {
  const NetworkFailure(
      {super.message = 'No internet connection. Please check your network.'});
}

class EncryptionFailure extends Failure {
  const EncryptionFailure(
      {super.message = 'Could not process the file securely.'});
}

class PermissionFailure extends Failure {
  const PermissionFailure(
      {super.message = 'Permission denied. Please grant the required access.'});
}

class StorageFailure extends Failure {
  const StorageFailure({super.message = 'File operation failed.'});
}

class SubscriptionFailure extends Failure {
  const SubscriptionFailure({super.message = 'Subscription action failed.'});
}

class NotFoundFailure extends Failure {
  const NotFoundFailure({super.message = 'The requested data was not found.'});
}

class ValidationFailure extends Failure {
  const ValidationFailure({required String message})
      : super(message: message);
}
