import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  StorageService._privateConstructor();

  static final StorageService instance = StorageService._privateConstructor();

  Future<String> _getFilePath(String fileName) async {
    Directory dir;
    if (kIsWeb) {
      throw UnsupportedError('File storage not supported on web');
    } else if (Platform.isAndroid || Platform.isIOS) {
      dir = await getApplicationDocumentsDirectory();
    } else {
      dir = await getApplicationSupportDirectory();
    }
    return '${dir.path}/$fileName';
  }

  Future<dynamic> readData(String fileName) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (fileName == 'books.json' || fileName == 'sessions.json') {
        // Use file storage if possible
        final path = await _getFilePath(fileName);
        final file = File(path);
        if (await file.exists()) {
          final contents = await file.readAsString();
          return jsonDecode(contents);
        } else {
          // Fallback to shared_preferences
          final jsonString = prefs.getString(fileName);
          if (jsonString == null) return null;
          return jsonDecode(jsonString);
        }
      } else {
        // For other keys, fallback to shared_preferences getString
        final jsonString = prefs.getString(fileName);
        if (jsonString == null) return null;
        return jsonDecode(jsonString);
      }
    } catch (_) {
      return null;
    }
  }

  Future<bool> writeData(String fileName, dynamic jsonData) async {
    try {
      final jsonString = jsonEncode(jsonData);
      final prefs = await SharedPreferences.getInstance();

      if (fileName == 'books.json' || fileName == 'sessions.json') {
        final path = await _getFilePath(fileName);
        final file = File(path);
        await file.writeAsString(jsonString);
        return true;
      } else {
        return await prefs.setString(fileName, jsonString);
      }
    } catch (_) {
      return false;
    }
  }
}
