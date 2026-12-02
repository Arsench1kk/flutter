import 'api_exception.dart';

typedef Json = Map<String, Object?>;

T readField<T>(String name, T Function() read) {
  try {
    return read();
  } on TypeError {
    throw FormatException('invalid field $name');
  } on FormatException catch (error) {
    throw FormatException('$name: ${error.message}');
  } on ArgumentError {
    throw FormatException('invalid field $name');
  }
}

T parseResource<T>(String resource, T Function() parse) {
  try {
    return readField('response', parse);
  } on FormatException catch (error) {
    throw BadResponseException('$resource: ${error.message}');
  }
}
