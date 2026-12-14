import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pet_hotel/providers/theme_provider.dart';
import 'package:pet_hotel/widgets/brand.dart';
import 'package:pet_hotel/widgets/neumorphic.dart';

void main() {
  test('mode tema berputar: sistem -> terang -> gelap -> sistem', () {
    expect(nextThemeMode(ThemeMode.system), ThemeMode.light);
    expect(nextThemeMode(ThemeMode.light), ThemeMode.dark);
    expect(nextThemeMode(ThemeMode.dark), ThemeMode.system);
  });

  test('mode tersimpan dibaca kembali; nilai tidak dikenal = sistem', () {
    expect(themeModeFromName('dark'), ThemeMode.dark);
    expect(themeModeFromName('light'), ThemeMode.light);
    expect(themeModeFromName(null), ThemeMode.system);
    expect(themeModeFromName('ngawur'), ThemeMode.system);
  });

  test('tema terang dan gelap memakai palet coklat yang sesuai', () {
    final light = buildPawcationTheme(Brightness.light);
    final dark = buildPawcationTheme(Brightness.dark);
    expect(light.extension<NeuPalette>()!.base, NeuPalette.light.base);
    expect(dark.extension<NeuPalette>()!.base, NeuPalette.dark.base);
    expect(light.scaffoldBackgroundColor, NeuPalette.light.base);
    expect(dark.brightness, Brightness.dark);
  });
}
