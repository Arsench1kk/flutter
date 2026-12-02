import 'package:flutter/foundation.dart';

abstract interface class UserRepository {
  Future<List<String>> fetchUsers();
}

enum Result { data, empty, error }

class FakeUserRepository implements UserRepository {
  Result next = Result.data;

  @override
  Future<List<String>> fetchUsers() async {
    final result = next;
    next = Result.data;
    await Future<void>.delayed(const Duration(milliseconds: 350));
    return switch (result) {
      Result.data => const ['Amina', 'Daniyar'],
      Result.empty => const [],
      Result.error => throw const LoadFailed(),
    };
  }
}

class LoadFailed implements Exception {
  const LoadFailed();
}

enum UsersState { loading, error, empty, data }

class UsersModel extends ChangeNotifier {
  UsersModel(this._repository);

  final UserRepository _repository;
  UsersState _state = UsersState.loading;
  List<String> _users = const [];
  bool _busy = false;
  bool _disposed = false;

  UsersState get state => _state;
  List<String> get users => _users;

  Future<void> load() async {
    if (_busy || _disposed) return;
    _busy = true;
    _state = UsersState.loading;
    notifyListeners();
    try {
      _users = List.unmodifiable(await _repository.fetchUsers());
      _state = _users.isEmpty ? UsersState.empty : UsersState.data;
    } on LoadFailed {
      _state = UsersState.error;
    } finally {
      _busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
