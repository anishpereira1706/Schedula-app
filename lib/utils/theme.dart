import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SchedulaTheme {
  static const Color primaryTeal = Color(0xFF00BFA5);
  static const Color background = Color(0xFFF8FAFB);
  static const Color textDark = Color(0xFF2D3142);
  static const Color textGrey = Color(0xFF9094A6);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryTeal,
        primary: primaryTeal,
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: background,
      // Fix: Using CardThemeData explicitly to resolve the type error
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: Colors.black.withOpacity(0.05)),
        ),
      ),
      textTheme: GoogleFonts.poppinsTextTheme().copyWith(
        displayLarge: GoogleFonts.poppins(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: textDark,
        ),
        titleLarge: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textDark,
        ),
      ),
    );
  }
}