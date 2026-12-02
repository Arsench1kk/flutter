import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../api/json_fields.dart';

class CatalogueCache {
  const CatalogueCache({this.directory = getApplicationDocumentsDirectory});

  final Future<Directory> Function() directory;

  Future<Json?> read(String query) async {
    try {
      final file = await _file();
      final decoded = jsonDecode(await file.readAsString()) as Json;
      return decoded['query'] == query ? decoded['response'] as Json : null;
    } on FileSystemException {
      return null;
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  Future<void> write(String query, Json response) async {
    try {
      final file = await _file();
      final pending = File('${file.path}.pending');
      await pending.writeAsString(
        jsonEncode({'query': query, 'response': response}),
        flush: true,
      );
      await pending.rename(file.path);
    } on FileSystemException catch (error) {
      if (kDebugMode) {
        log('Could not write catalogue cache', name: 'storage', error: error);
      }
    }
  }

  Future<File> _file() async =>
      File('${(await directory()).path}/reading-shelf-catalogue.json');
}
