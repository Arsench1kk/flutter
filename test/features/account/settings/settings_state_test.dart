import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:reading_shelf/core/api/api_exception.dart';
import 'package:reading_shelf/core/storage/settings_store.dart';
import 'package:reading_shelf/features/account/settings/settings_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'theme, default search and photo path are restored from storage',
    () async {
      SharedPreferences.setMockInitialValues({});
      final directory = await Directory.systemTemp.createTemp(
        'shelf-settings-test',
      );
      addTearDown(() => directory.delete(recursive: true));
      final prefs = await SharedPreferences.getInstance();
      final store = SettingsStore(prefs, directory);
      final state = SettingsState(store);
      addTearDown(state.dispose);
      await state.setDark(true);
      await state.setDefaultQuery('Austen');
      final source = await File('${directory.path}/picker-cache.jpg')
          .writeAsBytes([1, 2, 3]);
      await state.setPhoto(source.path);
      await source.delete();

      final restored = SettingsState(store);
      addTearDown(restored.dispose);
      expect(restored.dark, isTrue);
      expect(restored.defaultQuery, 'Austen');
      expect(await restored.photo?.readAsBytes(), [1, 2, 3]);
      await state.setPhoto(source.path);
      expect(state.error, isA<StorageException>());
      expect(restored.photo?.path, state.photo?.path);
    },
  );
}
