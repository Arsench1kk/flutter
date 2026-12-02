import 'package:flutter_test/flutter_test.dart';
import 'package:reading_shelf/features/catalogue/book.dart';
import 'package:reading_shelf/features/catalogue/edition.dart';

void main() {
  test('an edition round-trips and rejects non-string titles', () {
    const json = {'key': '/books/OL51709286M', 'title': 'The Hobbit'};
    final edition = Edition.fromJson(json);
    expect(edition.toJson(), json);
    expect(
      () => Edition.fromJson({...json, 'title': 1}),
      throwsFormatException,
    );
  });

  test('a book round-trips nested editions, nullable metadata and num', () {
    final book = Book.fromJson({
      'key': 'OL27482W',
      'title': 'The Hobbit',
      'first_publish_year': 1937.0,
      'editions': {
        'docs': [
          {'key': '/books/OL51709286M', 'title': 'The Hobbit'},
        ],
      },
    });
    expect(book.key, '/works/OL27482W');
    expect(book.author, isNull);
    expect(book.year, 1937);
    expect(book.edition?.title, 'The Hobbit');
    expect(Book.fromJson(book.toJson()).toJson(), book.toJson());
  });

  test('book points at malformed nested fields', () {
    expect(
      () => Book.fromJson({
        'key': '/works/OL1W',
        'title': 'Example',
        'editions': 17,
      }),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'field',
          contains('editions.docs'),
        ),
      ),
    );
  });
}
