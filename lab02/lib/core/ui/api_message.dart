import '../api/api_exception.dart';

String apiMessage(ApiException error) => switch (error) {
  NoConnectionException() => 'You are offline. Reconnect and retry.',
  UnauthorizedException() => 'Your session has expired. Please sign in again.',
  NotFoundException() => 'This item is no longer available.',
  ClientException(:final status) => 'The request failed (HTTP $status).',
  ServerException(:final status) => 'The server is unavailable (HTTP $status).',
  BadResponseException() => 'The server returned an unreadable response.',
  InvalidCredentialsException() => 'Check the demo email and password.',
  ConfigurationException() =>
    'Set an HTTPS shelf server or use the defence demo.',
  StorageException() => 'Could not save or read data on this device.',
};
