import 'package:flutter_test/flutter_test.dart';
import 'package:reading_shelf/features/shelf/fake_shelf_repository.dart';
import 'package:reading_shelf/features/shelf/shelf_entry.dart';
import 'package:reading_shelf/features/shelf/shelf_form_rules.dart';

void main() {
  test('shelf entry round-trips a date and a num', () {
    final sample = FakeShelfRepository.sample.copyWith(status: 'Finished');
    final parsed = ShelfEntry.fromJson({...sample.toJson(), 'pagesRead': 48.0});
    expect(parsed.toJson(), sample.toJson());
    expect(parsed.finished, isTrue);
  });

  test('shelf entry rejects invalid field types, dates and statuses', () {
    final json = FakeShelfRepository.sample.toJson();
    for (final (key, value) in [
      ('pagesRead', '48'),
      ('targetDate', 'next week'),
      ('status', 'other'),
    ]) {
      expect(
        () => ShelfEntry.fromJson({...json, key: value}),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'field',
            contains(key),
          ),
        ),
      );
    }
  });

  test('form requires a title and a non-negative integer', () {
    expect(titleError(' '), isNotNull);
    expect(titleError('The Hobbit'), isNull);
    expect(pagesError('-1'), isNotNull);
    expect(pagesError('2.5'), isNotNull);
    expect(pagesError('0'), isNull);
    expect(pagesError(' 48 '), isNull);
  });
}
