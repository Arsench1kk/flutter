sealed class ApiException implements Exception {
  const ApiException();
}

final class NoConnectionException extends ApiException {
  const NoConnectionException();
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException();
}

final class NotFoundException extends ApiException {
  const NotFoundException();
}

final class ClientException extends ApiException {
  const ClientException(this.status);
  final int status;
}

final class ServerException extends ApiException {
  const ServerException(this.status);
  final int status;
}

final class BadResponseException extends ApiException {
  const BadResponseException(this.message);
  final String message;

  @override
  String toString() => 'BadResponseException: $message';
}

final class InvalidCredentialsException extends ApiException {
  const InvalidCredentialsException();
}

final class ConfigurationException extends ApiException {
  const ConfigurationException();
}

final class StorageException extends ApiException {
  const StorageException();
}
