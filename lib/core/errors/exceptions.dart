/// Domain-level exception types.
/// Thrown by data sources; mapped to [Failure] by repositories.
class ServerException implements Exception {
  const ServerException({this.message = 'A server error occurred.'});
  final String message;

  @override
  String toString() => 'ServerException: $message';
}

class AuthException implements Exception {
  const AuthException({this.message = 'Authentication error.'});
  final String message;

  @override
  String toString() => 'AuthException: $message';
}

class CacheException implements Exception {
  const CacheException({this.message = 'A local storage error occurred.'});
  final String message;

  @override
  String toString() => 'CacheException: $message';
}

class NetworkException implements Exception {
  const NetworkException({this.message = 'No internet connection.'});
  final String message;

  @override
  String toString() => 'NetworkException: $message';
}

class EncryptionException implements Exception {
  const EncryptionException({this.message = 'Encryption/decryption failed.'});
  final String message;

  @override
  String toString() => 'EncryptionException: $message';
}

class PermissionException implements Exception {
  const PermissionException({this.message = 'Required permission denied.'});
  final String message;

  @override
  String toString() => 'PermissionException: $message';
}

class StorageException implements Exception {
  const StorageException({this.message = 'File storage operation failed.'});
  final String message;

  @override
  String toString() => 'StorageException: $message';
}

class SubscriptionException implements Exception {
  const SubscriptionException({this.message = 'Subscription error.'});
  final String message;

  @override
  String toString() => 'SubscriptionException: $message';
}
