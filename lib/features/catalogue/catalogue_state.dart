import '../../core/api/api_exception.dart';
import '../../core/ui/feature_state.dart';
import 'book.dart';
import 'catalogue_repository.dart';

final class CatalogueState extends FeatureState {
  CatalogueState(this._repository, this._query);

  final CatalogueRepository _repository;
  String _query;
  List<Book> _books = const [];
  ApiException? _error;
  bool _loading = false;
  bool _stale = false;

  String get query => _query;
  List<Book> get books => _books;
  ApiException? get error => _error;
  bool get loading => _loading;
  bool get stale => _stale;

  Future<void> load([String? search]) async {
    if (_loading) return;
    final term = search?.trim();
    if (term != null && term.isNotEmpty) _query = term;
    _loading = true;
    _error = null;
    _stale = false;
    changed();
    try {
      final result = await _repository.search(_query);
      _books = result.books;
      _stale = result.stale;
    } on ApiException catch (error) {
      _error = error;
    } finally {
      _loading = false;
      changed();
    }
  }
}
