import 'catalogue_result.dart';

abstract interface class CatalogueRepository {
  Future<CatalogueResult> search(String query);
}
