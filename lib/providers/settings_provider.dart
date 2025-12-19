import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';


class AppSettings {
  final ThemeMode themeMode;
  final bool notificationsEnabled;
  final int defaultSessionDuration; // in minutes
  final double fontSize;

  AppSettings({
    required this.themeMode,
    required this.notificationsEnabled,
    required this.defaultSessionDuration,
    required this.fontSize,
  });

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? notificationsEnabled,
    int? defaultSessionDuration,
    double? fontSize,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      defaultSessionDuration: defaultSessionDuration ?? this.defaultSessionDuration,
      fontSize: fontSize ?? this.fontSize,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode.name,
        'notificationsEnabled': notificationsEnabled,
        'defaultSessionDuration': defaultSessionDuration,
        'fontSize': fontSize,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    ThemeMode mode;
    switch (json['themeMode'] as String?) {
      case 'light':
        mode = ThemeMode.light;
        break;
      case 'dark':
        mode = ThemeMode.dark;
        break;
      case 'system':
      default:
        mode = ThemeMode.system;
        break;
    }
    return AppSettings(
      themeMode: mode,
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      defaultSessionDuration: json['defaultSessionDuration'] as int? ?? 25,
      fontSize: (json['fontSize'] as num?)?.toDouble() ?? 16.0,
    );
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier();
});

class SettingsNotifier extends StateNotifier<AppSettings> {
  static const _prefKey = 'appSettings';

  SettingsNotifier()
      : super(AppSettings(
          themeMode: ThemeMode.system,
          notificationsEnabled: true,
          defaultSessionDuration: 25,
          fontSize: 16,
        )) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_prefKey);
      if (jsonString != null) {
        final Map<String, dynamic> json =
            Map<String, dynamic>.from(await Future.value(jsonDecode(jsonString)));
        final newSettings = AppSettings.fromJson(json);
        state = newSettings;
      }
    } catch (_) {
      // Keep default settings on error
    }
  }

  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, jsonEncode(state.toJson()));
    } catch (_) {
      // ignore save error
    }
  }

  Future<void> updateThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _saveSettings();
  }

  Future<void> updateNotificationsEnabled(bool enabled) async {
    state = state.copyWith(notificationsEnabled: enabled);
    await _saveSettings();
  }

  Future<void> updateDefaultSessionDuration(int minutes) async {
    state = state.copyWith(defaultSessionDuration: minutes);
    await _saveSettings();
  }

  Future<void> updateFontSize(double fontSize) async {
    state = state.copyWith(fontSize: fontSize);
    await _saveSettings();
  }

  Future<void> resetSettings() async {
    state = AppSettings(
      themeMode: ThemeMode.system,
      notificationsEnabled: true,
      defaultSessionDuration: 25,
      fontSize: 16,
    );
    await _saveSettings();
  }
}
