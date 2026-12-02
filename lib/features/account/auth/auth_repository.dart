import '../../../core/api/api_exception.dart';
import '../../../core/storage/secure_store.dart';

final class AuthRepository {
  const AuthRepository(this._store);

  static const email = 'reader@example.com';
  static const password = 'read1234';
  final SecureStore _store;

  Future<bool> hasSession() => _store.hasSession();

  Future<void> signIn(String email, String password) async {
    if (email.toLowerCase().trim() != AuthRepository.email ||
        password != AuthRepository.password) {
      throw const InvalidCredentialsException();
    }
    await _store.saveToken('reading-shelf-demo-session');
  }

  Future<void> signOut() => _store.clear();
}
