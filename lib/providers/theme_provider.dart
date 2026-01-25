import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/theme.dart';

class AppThemeConfig {
  final ThemeMode mode;
  final AppColorPreset preset;

  const AppThemeConfig({
    this.mode = ThemeMode.system,
    this.preset = AppColorPreset.lavender,
  });

  AppThemeConfig copyWith({
    ThemeMode? mode,
    AppColorPreset? preset,
  }) {
    return AppThemeConfig(
      mode: mode ?? this.mode,
      preset: preset ?? this.preset,
    );
  }
}

class ThemeNotifier extends StateNotifier<AppThemeConfig> {
  ThemeNotifier() : super(const AppThemeConfig()) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();

    // Load Mode
    final modeIndex = prefs.getInt('theme_mode') ?? ThemeMode.system.index;
    final mode = ThemeMode.values[modeIndex];

    // Load Preset
    final presetName = prefs.getString('theme_preset');
    final preset = AppColorPreset.values.firstWhere(
      (e) => e.name == presetName,
      orElse: () => AppColorPreset.lavender,
    );

    state = AppThemeConfig(mode: mode, preset: preset);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(mode: mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme_mode', mode.index);
  }

  Future<void> setColorPreset(AppColorPreset preset) async {
    state = state.copyWith(preset: preset);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme_preset', preset.name);
  }
}

final themeProvider =
    StateNotifierProvider<ThemeNotifier, AppThemeConfig>((ref) {
  return ThemeNotifier();
});
