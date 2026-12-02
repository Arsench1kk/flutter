import '../../core/api/api_exception.dart';
import 'book.dart';
import 'catalogue_repository.dart';
import 'catalogue_result.dart';
import 'edition.dart';

final class FakeCatalogueRepository implements CatalogueRepository {
  FakeCatalogueRepository({this.offline = false});

  bool offline;
  ApiException? failNext;

  static const books = [
    Book(
      key: '/works/OL27482W',
      title: 'The Hobbit',
      author: 'J.R.R. Tolkien',
      year: 1937,
      edition: Edition(key: '/books/OL51709286M', title: 'The Hobbit'),
    ),
    Book(
      key: '/works/OL27448W',
      title: 'The Fellowship of the Ring',
      author: 'J.R.R. Tolkien',
      year: 1954,
      edition: Edition(
        key: '/books/OL51709298M',
        title: 'The Fellowship of the Ring',
      ),
    ),
    Book(
      key: '/works/OL27479W',
      title: 'The Two Towers',
      author: 'J.R.R. Tolkien',
      year: 1954,
    ),
    Book(
      key: '/works/OL27484W',
      title: 'The Return of the King',
      author: 'J.R.R. Tolkien',
      year: 1955,
    ),
    Book(
      key: '/works/OL27578W',
      title: 'The Silmarillion',
      author: 'J.R.R. Tolkien',
      year: 1977,
    ),
  ];

  @override
  Future<CatalogueResult> search(String query) async {
    final error = failNext;
    failNext = null;
    if (error != null) throw error;
    final term = query.toLowerCase();
    return CatalogueResult(
      books
          .where(
            (book) => '${book.title} ${book.author ?? ''}'
                .toLowerCase()
                .contains(term),
          )
          .toList(),
      stale: offline,
    );
  }
}
