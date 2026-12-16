sealed class AppException implements Exception {
  const AppException(this.message);
  final String message;
}

final class ServerException extends AppException {
  const ServerException(super.message);
}

final class CacheException extends AppException {
  const CacheException(super.message);
}

final class UnauthorizedException extends AppException {
  const UnauthorizedException(super.message);
}

final class NotFoundException extends AppException {
  const NotFoundException(super.message);
}
