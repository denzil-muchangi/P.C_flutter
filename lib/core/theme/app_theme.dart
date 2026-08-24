import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: .fromSeed(
        seedColor: .deepPurple,
        brightness: .dark,
        surface: .black,
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(.dark()),
      scaffoldBackgroundColor: .black,
    );
  }

  // Glassmorphic constants for 2026 XR rules
  static const double glassBlur = 18.0;
  static const double glassOpacity = 0.15;
  static const double glassBorderOpacity = 0.2;
  static const double glassCornerRadius = 32.0;
}
