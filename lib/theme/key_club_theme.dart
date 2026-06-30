import 'package:flutter/material.dart';

/// Key Club International brand palette and theme.
///
/// Colors are taken from the official Key Club Brand Guide:
///   Blue  #003366  (primary)
///   Gold  #B49759  (accent / "secondary gold")
/// plus the supporting brand swatches used sparingly for status accents.
class KeyClubColors {
  KeyClubColors._();

  /// Primary brand blue.
  static const Color blue = Color(0xFF003366);

  /// A slightly lighter blue used for gradients / surfaces.
  static const Color blueLight = Color(0xFF0A4A8F);

  /// Brand "bright blue" accent.
  static const Color brightBlue = Color(0xFF00AEEF);

  /// Brand gold / tan accent.
  static const Color gold = Color(0xFFB49759);

  /// A warmer, brighter gold for highlights & active states.
  static const Color goldBright = Color(0xFFD4AF37);

  static const Color black = Color(0xFF231F20);
  static const Color red = Color(0xFFC41230);
  static const Color sageGreen = Color(0xFF729849);

  static const Color cream = Color(0xFFF7F4EC);
  static const Color surface = Colors.white;
}

class KeyClubTheme {
  KeyClubTheme._();

  static ThemeData get theme {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: KeyClubColors.cream,
      colorScheme: ColorScheme.fromSeed(
        seedColor: KeyClubColors.blue,
        primary: KeyClubColors.blue,
        secondary: KeyClubColors.gold,
        surface: KeyClubColors.surface,
        brightness: Brightness.light,
      ),
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: KeyClubColors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
      ),
      textTheme: base.textTheme.apply(
        bodyColor: KeyClubColors.black,
        displayColor: KeyClubColors.blue,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: KeyClubColors.gold,
          foregroundColor: KeyClubColors.blue,
          elevation: 2,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.4,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        labelStyle: const TextStyle(color: KeyClubColors.blue),
        floatingLabelStyle: const TextStyle(
          color: KeyClubColors.blue,
          fontWeight: FontWeight.bold,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: KeyClubColors.gold),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: KeyClubColors.gold, width: 1.4),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: KeyClubColors.blue, width: 2),
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 3,
        shadowColor: KeyClubColors.blue.withValues(alpha: 0.18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
