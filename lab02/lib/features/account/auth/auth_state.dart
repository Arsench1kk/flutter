import '../../../core/api/api_exception.dart';
import '../../../core/ui/feature_state.dart';
import 'auth_repository.dart';

final class AuthState extends FeatureState {
  AuthState(this._repository, {required this._signedIn, this._error});

  final AuthRepository _repository;
  bool _signedIn;
  bool _loading = false;
  ApiException? _error;

  bool get signedIn => _signedIn;
  bool get loading => _loading;
  ApiException? get error => _error;

  Future<void> signIn(String email, String password) => _change(() async {
    await _repository.signIn(email, password);
    return true;
  });

  Future<void> signOut() => _change(() async {
    await _repository.signOut();
    return false;
  });

  Future<void> _change(Future<bool> Function() change) async {
    if (_loading) return;
    _loading = true;
    _error = null;
    changed();
    try {
      _signedIn = await change();
    } on ApiException catch (error) {
      _error = error;
    } finally {
      _loading = false;
      changed();
    }
  }
}
