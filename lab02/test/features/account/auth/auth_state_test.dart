import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reading_shelf/core/api/api_exception.dart';
import 'package:reading_shelf/core/storage/secure_store.dart';
import 'package:reading_shelf/features/account/auth/auth_repository.dart';
import 'package:reading_shelf/features/account/auth/auth_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('login stores a session, sign out removes it and invalid credentials are typed', () async {
    FlutterSecureStorage.setMockInitialValues({});
    const store = SecureStore(FlutterSecureStorage());
    const repository = AuthRepository(store);
    final state = AuthState(repository, signedIn: false);
    addTearDown(state.dispose);
    await state.signIn(AuthRepository.email, 'wrong-password');
    expect(state.error, isA<InvalidCredentialsException>());
    expect(state.signedIn, isFalse);
    await state.signIn(AuthRepository.email, AuthRepository.password);
    expect(state.signedIn, isTrue);
    expect(await repository.hasSession(), isTrue);
    await state.signOut();
    expect(await repository.hasSession(), isFalse);
  });
}
