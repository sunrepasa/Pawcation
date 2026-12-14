import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Menyimpan pilihan tema (ikuti sistem / terang / gelap) di perangkat.
class ThemeProvider extends ChangeNotifier {
  static const _key = 'theme_mode';

  ThemeMode mode = ThemeMode.system;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      mode = themeModeFromName(prefs.getString(_key));
      notifyListeners();
    } catch (_) {
      // Bila gagal dibaca, tetap pakai mode sistem.
    }
  }

  /// Urutan: sistem -> terang -> gelap -> sistem.
  Future<void> cycle() async {
    mode = nextThemeMode(mode);
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, mode.name);
    } catch (_) {}
  }
}

ThemeMode themeModeFromName(String? name) => ThemeMode.values.firstWhere(
      (m) => m.name == name,
      orElse: () => ThemeMode.system,
    );

ThemeMode nextThemeMode(ThemeMode m) => switch (m) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };

String themeModeLabel(ThemeMode m) => switch (m) {
      ThemeMode.system => 'Ikuti sistem',
      ThemeMode.light => 'Mode terang',
      ThemeMode.dark => 'Mode gelap',
    };

IconData themeModeIcon(ThemeMode m) => switch (m) {
      ThemeMode.system => Icons.brightness_auto,
      ThemeMode.light => Icons.light_mode,
      ThemeMode.dark => Icons.dark_mode,
    };
