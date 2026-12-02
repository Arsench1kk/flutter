import 'package:flutter_test/flutter_test.dart';
import 'package:interview_form/validation.dart';

void main() {
  test('validates a required email without a widget tree', () {
    expect(validateEmail('  '), 'Enter your email');
    expect(validateEmail('student@invalid'), 'Enter a valid email');
    expect(validateEmail(' student@example.com '), isNull);
  });
}
