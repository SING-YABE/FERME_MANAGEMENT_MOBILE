import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palette de couleurs inspirée de la ferme
///
/// Utilise des tons naturels évoquant l'agriculture:
/// - Vert prairie pour les actions principales
/// - Brun terre pour les accents
/// - Jaune blé pour les éléments secondaires
class FarmColors {
  // Couleurs principales
  static const Color primaryGreen = Color(0xFF5E8B3A); // Vert prairie
  static const Color darkGreen = Color(0xFF3D5A29);
  static const Color lightGreen = Color(0xFF8DB560);

  // Couleurs secondaires
  static const Color brownEarth = Color(0xFF8B6F47); // Brun terre
  static const Color wheatYellow = Color(0xFFF4E5C3); // Jaune blé
  static const Color skyBlue = Color(0xFF87CEEB); // Bleu ciel

  // Couleurs de statut
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFE53935);
  static const Color info = Color(0xFF2196F3);

  // Couleurs neutres
  static const Color white = Color(0xFFFFFFF8);
  static const Color lightGrey = Color(0xFFF5F5F5);
  static const Color grey = Color(0xFF9E9E9E);
  static const Color darkGrey = Color(0xFF424242);
  static const Color black = Color(0xFF212121);
  static const Color background = Color(0xFFF6F8FA); // gris très clair
}

/// Thème de l'application
class AppTheme {
  /// Obtient le thème clair de l'application
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,

      // Schéma de couleurs
      colorScheme: ColorScheme.light(
        primary: FarmColors.primaryGreen,
        secondary: FarmColors.brownEarth,
        tertiary: FarmColors.wheatYellow,
        surface: FarmColors.white,
        error: FarmColors.error,
      ),

      // Couleur de fond
      scaffoldBackgroundColor: FarmColors.lightGrey,

      // Typographie avec Google Fonts
      textTheme: GoogleFonts.poppinsTextTheme().copyWith(
        displayLarge: GoogleFonts.poppins(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: FarmColors.darkGrey,
        ),
        displayMedium: GoogleFonts.poppins(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: FarmColors.darkGrey,
        ),
        displaySmall: GoogleFonts.poppins(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: FarmColors.darkGrey,
        ),
        headlineMedium: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: FarmColors.darkGrey,
        ),
        titleLarge: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w500,
          color: FarmColors.darkGrey,
        ),
        bodyLarge: GoogleFonts.poppins(
          fontSize: 16,
          color: FarmColors.darkGrey,
        ),
        bodyMedium: GoogleFonts.poppins(
          fontSize: 14,
          color: FarmColors.darkGrey,
        ),
      ),

      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: FarmColors.primaryGreen,
        foregroundColor: FarmColors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: FarmColors.white,
        ),
      ),

      // Boutons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: FarmColors.primaryGreen,
          foregroundColor: FarmColors.white,
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // Cartes
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        color: FarmColors.white,
      ),

      // Champs de texte
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: FarmColors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: FarmColors.grey.withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: FarmColors.grey.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: FarmColors.primaryGreen, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: FarmColors.error, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        labelStyle: GoogleFonts.poppins(color: FarmColors.grey),
        hintStyle: GoogleFonts.poppins(color: FarmColors.grey),
      ),
    );
  }
}