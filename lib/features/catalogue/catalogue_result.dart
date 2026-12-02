import 'book.dart';

final class CatalogueResult {
  CatalogueResult(List<Book> books, {this.stale = false})
    : books = List.unmodifiable(books);

  final List<Book> books;
  final bool stale;
}
