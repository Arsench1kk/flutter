import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._prefs, {
    required this._dark,
    required this._city,
    this._developerHost,
  });

  static const darkKey = 'darkMode';
  static const cityKey = 'cityFilter';
  static const developerHostKey = 'developerApiHost';

  final SharedPreferencesAsync _prefs;
  bool _dark;
  String? _city;
  String? _developerHost;
  Future<void> _pendingWrite = Future.value();

  bool get dark => _dark;
  String? get city => _city;
  String? get developerHost => _developerHost;

  Future<void> setDark(bool value) async {
    _dark = value;
    notifyListeners();
    await _persist(() => _prefs.setBool(darkKey, value));
  }

  Future<void> setCity(String? city) async {
    _city = city;
    notifyListeners();
    await _persist(
      () => city == null
          ? _prefs.remove(cityKey)
          : _prefs.setString(cityKey, city),
    );
  }

  Future<void> setDeveloperHost(String? host) async {
    await _persist(
      () => host == null
          ? _prefs.remove(developerHostKey)
          : _prefs.setString(developerHostKey, host),
    );
    _developerHost = host;
    notifyListeners();
  }

  Future<void> _persist(Future<void> Function() write) {
    final result = _pendingWrite.then((_) => write());
    _pendingWrite = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }
}
