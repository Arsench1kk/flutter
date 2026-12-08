import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/api_exception.dart';

final class SettingsStore {
  const SettingsStore(this._prefs, this.directory);

  final SharedPreferences _prefs;
  final Directory directory;

  static Future<SettingsStore> open() async => SettingsStore(
    await SharedPreferences.getInstance(),
    await getApplicationDocumentsDirectory(),
  );

  bool get dark => _prefs.getBool('theme.dark') ?? false;
  String get defaultQuery =>
      _prefs.getString('catalogue.default_query') ?? 'Tolkien';

  File? get photo {
    final name = _prefs.getString('profile.photo');
    return name == null ? null : File('${directory.path}/$name');
  }

  Future<void> saveDark(bool value) =>
      _save(() => _prefs.setBool('theme.dark', value));

  Future<void> saveQuery(String value) =>
      _save(() => _prefs.setString('catalogue.default_query', value));

  Future<File> savePhoto(String source) async {
    final old = photo;
    final name = 'profile-${DateTime.now().microsecondsSinceEpoch}.jpg';
    final target = File('${directory.path}/$name');
    try {
      await File(source).copy(target.path);
      try {
        await _save(() => _prefs.setString('profile.photo', name));
      } on StorageException {
        await _delete(target);
        rethrow;
      }
      if (old != null) await _delete(old);
      return target;
    } on FileSystemException {
      throw const StorageException();
    }
  }

  Future<void> _delete(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      // A superseded photo is no longer used by the app.
    }
  }

  Future<void> _save(Future<bool> Function() action) async {
    try {
      if (!await action()) throw const StorageException();
    } on PlatformException {
      throw const StorageException();
    }
  }
}
