import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class ValColors {
  static const Color background = Color(0xFFFAF7F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceWarm = Color(0xFFF3ECE8);
  static const Color espresso = Color(0xFF241C19);
  static const Color inkMuted = Color(0xFF6E625C);
  static const Color blush = Color(0xFFE9D5D2);
  static const Color blushDeep = Color(0xFFB9827C);
  static const Color border = Color(0xFFEAE2DC);
  static const Color success = Color(0xFF2E6F4E);
  static const Color warning = Color(0xFFB5762A);
  static const Color danger = Color(0xFFB33E3E);
}

class AppTheme {
  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: ValColors.background,
      colorScheme: const ColorScheme.light(
        primary: ValColors.espresso,
        onPrimary: Colors.white,
        secondary: ValColors.blushDeep,
        onSecondary: Colors.white,
        surface: ValColors.surface,
        onSurface: ValColors.espresso,
        outline: ValColors.border,
      ),
      textTheme: TextTheme(
        displaySmall: GoogleFonts.cormorantGaramond(
          fontSize: 30,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.6,
          color: ValColors.espresso,
        ),
        headlineMedium: GoogleFonts.cormorantGaramond(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
          color: ValColors.espresso,
        ),
        titleLarge: GoogleFonts.plusJakartaSans(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: ValColors.espresso,
        ),
        titleMedium: GoogleFonts.plusJakartaSans(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: ValColors.espresso,
        ),
        bodyMedium: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          color: ValColors.espresso,
        ),
        bodySmall: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          color: ValColors.inkMuted,
        ),
        labelLarge: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: ValColors.espresso,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: ValColors.background,
        foregroundColor: ValColors.espresso,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: ValColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: ValColors.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ValColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: ValColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: ValColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: ValColors.blushDeep, width: 1.4),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ValColors.espresso,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(double.infinity, 54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: ValColors.surface,
        selectedColor: ValColors.blush,
        side: const BorderSide(color: ValColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        labelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: ValColors.espresso,
        ),
      ),
    );
  }
}
