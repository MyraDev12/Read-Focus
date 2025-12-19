import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Keys for preferences
const String darkModeKey = 'dark_mode';
const String notificationsKey = 'notifications_enabled';

// Settings state provider
final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier();
});

class SettingsState {
  final bool darkMode;
  final bool notificationsEnabled;

  SettingsState({
    required this.darkMode,
    required this.notificationsEnabled,
  });

  SettingsState copyWith({
    bool? darkMode,
    bool? notificationsEnabled,
  }) {
    return SettingsState(
      darkMode: darkMode ?? this.darkMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier()
      : super(SettingsState(darkMode: false, notificationsEnabled: true)) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final darkMode = prefs.getBool(darkModeKey) ?? false;
    final notificationsEnabled = prefs.getBool(notificationsKey) ?? true;
    state = SettingsState(
      darkMode: darkMode,
      notificationsEnabled: notificationsEnabled,
    );
  }

  Future<void> setDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(darkModeKey, value);
    state = state.copyWith(darkMode: value);
  }

  Future<void> setNotificationsEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(notificationsKey, value);
    state = state.copyWith(notificationsEnabled: value);
  }
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Dark Mode'),
            value: settings.darkMode,
            onChanged: (value) async {
              await settingsNotifier.setDarkMode(value);
              // Optionally notify app to rebuild theme if needed
            },
            secondary: const Icon(Icons.dark_mode),
          ),
          SwitchListTile(
            title: const Text('Enable Notifications'),
            value: settings.notificationsEnabled,
            onChanged: (value) async {
              await settingsNotifier.setNotificationsEnabled(value);
            },
            secondary: const Icon(Icons.notifications),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'ReadFocus',
                applicationVersion: '1.0.0',
                applicationLegalese: '© 2024 ReadFocus Inc.',
                children: [
                  const Text(
                      'ReadFocus helps you track your reading sessions and improve your focus.'),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}