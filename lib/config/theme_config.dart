import 'package:flutter/material.dart';

/// Luxury Dark Theme Configuration
/// Based on high-end food ordering app design
class LuxuryTheme {
  // ============ COLORS ============

  // NGP Brand Colors
  static const Color ngpBlue = Color(0xFF005BAA); // Institutional Blue
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color pureBlack = Color(0xFF1A1A1A);
  static const Color softBlue = Color(0xFFE7F1FF);
  static const Color backgroundGray = Color(0xFFF8F9FA);
  static const Color lightBorder = Color(0xFFDEE2E6);

  // Legacy/Alias Constants (for compatibility)
  static const Color white = pureWhite;
  static const Color vibrantGold = ngpBlue;
  static const Color darkBorder = lightBorder;
  static const Color charcoal = softBlue;
  static const Color darkText = pureBlack;
  static const Color black = pureBlack;
  static const Color darkGray = Color(0xFF4A4A4A);
  static const Color mediumGray = Color(0xFF1A1A1A); // Use pure black for text
  static const Color lightGray = Color(0xFF6C757D); // Medium gray for secondary text

  // Functional Colors
  static const Color success = Color(0xFF28A745);
  static const Color error = Color(0xFFDC3545);
  static const Color warning = Color(0xFFFFC107);
  static const Color info = Color(0xFF17A2B8);

  // ============ GRADIENTS ============

  static const LinearGradient blueGradient = LinearGradient(
    colors: [Color(0xFF005BAA), Color(0xFF007BFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient softGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [pureWhite, backgroundGray],
  );

  // ============ SHADOWS ============

  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0x0D000000), // 5% black
      blurRadius: 10,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> softShadow = [
    BoxShadow(
      color: Color(0x08000000), // 3% black
      blurRadius: 5,
      offset: Offset(0, 2),
    ),
  ];

  // ============ BORDER RADIUS ============

  static const double radiusXS = 8.0;
  static const double radiusS = 12.0;
  static const double radiusM = 16.0;
  static const double radiusL = 20.0;
  static const double radiusXL = 24.0;

  // ============ TYPOGRAPHY ============

  static const TextStyle h1 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: pureBlack,
    letterSpacing: -0.5,
  );

  static const TextStyle h2 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: pureBlack,
  );

  static const TextStyle h3 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: ngpBlue,
  );

  static const TextStyle body1 = TextStyle(
    fontSize: 16,
    color: darkGray,
    height: 1.5,
  );

  static const TextStyle body2 = TextStyle(
    fontSize: 14,
    color: mediumGray,
    height: 1.4,
  );

  static const TextStyle price = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: ngpBlue,
  );

  static const TextStyle priceSmall = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: ngpBlue,
  );

  static const TextStyle buttonText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: pureWhite,
  );

  static const TextStyle buttonTextWhite = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: pureWhite,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: mediumGray,
  );

  static const TextStyle h4 = h3;

  static const double spacingXS = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 16.0;
  static const double spacingL = 24.0;
  static const double spacingXL = 32.0;
  static const double spacingXXL = 48.0;
  static const double radiusRound = 999.0;

  static const LinearGradient darkGradient = blueGradient;
  static const LinearGradient cardGradient = softGradient;
  static const LinearGradient goldGradient = blueGradient;
  static const List<BoxShadow> imageShadow = cardShadow;
  static const List<BoxShadow> goldGlow = cardShadow;

  // ============ THEME DATA ============

  static ThemeData get theme {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: backgroundGray,
      primaryColor: ngpBlue,
      colorScheme: ColorScheme.light(
        primary: ngpBlue,
        secondary: Color(0xFF007BFF),
        surface: pureWhite,
        error: error,
      ),

      // App Bar Theme
      appBarTheme: const AppBarTheme(
        backgroundColor: pureWhite,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: ngpBlue,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: IconThemeData(color: ngpBlue),
      ),

      // Card Theme
      cardTheme: CardThemeData(
        color: pureWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusM),
          side: const BorderSide(color: lightBorder, width: 0.5),
        ),
      ),

      // Input Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: pureWhite,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusS),
          borderSide: const BorderSide(color: lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusS),
          borderSide: const BorderSide(color: lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusS),
          borderSide: const BorderSide(color: ngpBlue, width: 1.5),
        ),
      ),

      // Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ngpBlue,
          foregroundColor: pureWhite,
          elevation: 2,
          shadowColor: ngpBlue.withValues(alpha: 0.2),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusS),
          ),
        ),
      ),
    );
  }
}

// Compatibility mappings for existing code
class RoyalTheme {
  static const pureBlack = LuxuryTheme.pureBlack;
  static const royalBlack = LuxuryTheme.ngpBlue;
  static const charcoal = LuxuryTheme.softBlue;
  static const darkGray = LuxuryTheme.mediumGray;
  static const royalGold = LuxuryTheme.ngpBlue;
  static const vibrantGold = LuxuryTheme.ngpBlue;
  static const lightGold = Color(0xFFE7F1FF);
  static const white = LuxuryTheme.pureWhite;
  static const lightGray = LuxuryTheme.darkGray;
  static const mediumGray = LuxuryTheme.mediumGray;
  static const grey = LuxuryTheme.mediumGray;

  static const goldGradient = LuxuryTheme.blueGradient;
  static final goldGlow = LuxuryTheme.cardShadow;
  static final cardShadow = LuxuryTheme.cardShadow;

  static const radiusSmall = LuxuryTheme.radiusS;
  static const radiusMedium = LuxuryTheme.radiusM;
  static const radiusLarge = LuxuryTheme.radiusL;
}
