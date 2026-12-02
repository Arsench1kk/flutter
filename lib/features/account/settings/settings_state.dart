import 'dart:io';

import '../../../core/api/api_exception.dart';
import '../../../core/storage/settings_store.dart';
import '../../../core/ui/feature_state.dart';

final class SettingsState extends FeatureState {
  SettingsState(this._store)
    : _dark = _store.dark,
      _query = _store.defaultQuery,
      _photo = _store.photo;

  final SettingsStore _store;
  bool _dark;
  String _query;
  File? _photo;
  bool _saving = false;
  ApiException? _error;

  bool get dark => _dark;
  String get defaultQuery => _query;
  File? get photo => _photo;
  bool get saving => _saving;
  ApiException? get error => _error;

  Future<void> setDark(bool value) => _save(() async {
    await _store.saveDark(value);
    _dark = value;
  });

  Future<void> setDefaultQuery(String value) => _save(() async {
    await _store.saveQuery(value);
    _query = value;
  });

  Future<void> setPhoto(String source) => _save(() async {
    _photo = await _store.savePhoto(source);
  });

  Future<void> _save(Future<void> Function() change) async {
    if (_saving) return;
    _saving = true;
    _error = null;
    changed();
    try {
      await change();
    } on ApiException catch (error) {
      _error = error;
    } finally {
      _saving = false;
      changed();
    }
  }
}
