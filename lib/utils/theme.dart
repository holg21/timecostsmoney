import 'package:flutter/material.dart';

enum AppColorPreset {
  lavender(Color(0xFF6750A4), 'Lavender'),
  ocean(Color(0xFF006994), 'Ocean'),
  forest(Color(0xFF228B22), 'Forest'),
  sunset(Color(0xFFFF5733), 'Sunset'),
  midnight(Color(0xFF191970), 'Midnight');

  final Color color;
  final String label;
  const AppColorPreset(this.color, this.label);
}

class AppTheme {
  static ThemeData getTheme(AppColorPreset preset, Brightness brightness) {
    final colorSchemeSeed = preset.color;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorSchemeSeed: colorSchemeSeed,
      // textTheme: GoogleFonts.interTextTheme(
      //   brightness == Brightness.dark ? ThemeData.dark().textTheme : ThemeData.light().textTheme
      // ),
      scaffoldBackgroundColor: brightness == Brightness.dark
          ? const Color(0xFF1C1B1F)
          : Colors.white,

      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(16), // Slightly rounder for aesthetic
          side: BorderSide(
              color: brightness == Brightness.dark
                  ? Colors.grey.shade800
                  : Colors.grey.shade200),
        ),
      ),

      // Enhance default UI elements
      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor: brightness == Brightness.dark
            ? const Color(0xFF1C1B1F)
            : Colors.white,
        scrolledUnderElevation: 0,
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
      ),
    );
  }
}
