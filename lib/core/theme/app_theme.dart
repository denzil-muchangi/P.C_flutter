import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.deepPurple,
        brightness: Brightness.dark,
        surface: Colors.black,
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(
        ThemeData(brightness: Brightness.dark).textTheme,
      ),
      scaffoldBackgroundColor: Colors.black,
    );
  }

  // Glassmorphic constants for 2026 XR rules
  static const double glassBlur = 18.0;
  static const double glassOpacity = 0.15;
  static const double glassBorderOpacity = 0.2;
  static const double glassCornerRadius = 32.0;
}
