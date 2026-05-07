import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const _lightBg = Color(0xFFF4F7FB);
  static const _darkBg = Color(0xFF101820);
  static const accent = Color(0xFF5E8CFF);
  static const mint = Color(0xFF62D2A2);
  static const coral = Color(0xFFFF8A7A);

  static ThemeData get light => _theme(
    brightness: Brightness.light,
    scaffold: _lightBg,
    surface: Colors.white.withValues(alpha: 0.72),
    text: const Color(0xFF172033),
  );

  static ThemeData get dark => _theme(
    brightness: Brightness.dark,
    scaffold: _darkBg,
    surface: const Color(0xFF162331).withValues(alpha: 0.76),
    text: const Color(0xFFEAF0F8),
  );

  static ThemeData _theme({
    required Brightness brightness,
    required Color scaffold,
    required Color surface,
    required Color text,
  }) {
    final scheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: brightness,
      primary: accent,
      secondary: mint,
      tertiary: coral,
      surface: surface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffold,
      textTheme: GoogleFonts.interTextTheme().apply(
        bodyColor: text,
        displayColor: text,
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? accent : null,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
