import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Light mode
  static const primary       = Color(0xFF1a5f4a);
  static const primaryLight  = Color(0xFF2d8b6e);
  static const primaryDark   = Color(0xFF0d3d2e);
  static const secondary     = Color(0xFFc9a227);
  static const secondaryLight= Color(0xFFe6c547);
  static const success       = Color(0xFF2e7d32);
  static const error         = Color(0xFFc62828);
  static const moyen         = Color(0xFFc9a227);

  static const fondClairPrimaire = Color(0xFFf8f9fa);
  static const fondCarteClaire   = Color(0xFFffffff);
  static const fondSecondClair   = Color(0xFFe0e0e0);
  static const texteSombre       = Color(0xFF1a1a1a);
  static const texteGrisClair    = Color(0xFF4a4a4a);

  // Dark mode
  static const fondSombre  = Color(0xFF0f172a);
  static const fondCarte   = Color(0xFF1e293b);
  static const fondSecond  = Color(0xFF334155);
  static const texteClaire = Color(0xFFf1f5f9);
  static const texteGris   = Color(0xFF94a3b8);
  static const primaryDark2= Color(0xFF4ade80);
  static const secondaryDark= Color(0xFFfbbf24);

  // Alias compatibilite
  static const jaune = secondary;
  static const vert  = primary;
  static const rouge = error;
  static const rdp   = Color(0xFFFF6F00);
  static const rpp   = Color(0xFF1565C0);
}

class AppTheme {
  static ThemeData get lightTheme => ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.fondClairPrimaire,
    colorScheme: const ColorScheme.light(
      primary:   AppColors.primary,
      secondary: AppColors.secondary,
      surface:   AppColors.fondCarteClaire,
      error:     AppColors.error,
    ),
    cardColor:    AppColors.fondCarteClaire,
    dividerColor: AppColors.fondSecondClair,
    textTheme: GoogleFonts.poppinsTextTheme(
      const TextTheme(
        bodyLarge:  TextStyle(color: AppColors.texteSombre),
        bodyMedium: TextStyle(color: AppColors.texteSombre),
        bodySmall:  TextStyle(color: AppColors.texteGrisClair),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.fondCarteClaire,
      foregroundColor: AppColors.texteSombre,
      elevation: 0,
      titleTextStyle: GoogleFonts.poppins(
        color: AppColors.texteSombre,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    ),
    useMaterial3: true,
  );

  static ThemeData get darkTheme => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.fondSombre,
    colorScheme: const ColorScheme.dark(
      primary:   AppColors.primaryDark2,
      secondary: AppColors.secondaryDark,
      surface:   AppColors.fondCarte,
      error:     Color(0xFFf87171),
    ),
    cardColor:    AppColors.fondCarte,
    dividerColor: AppColors.fondSecond,
    textTheme: GoogleFonts.poppinsTextTheme(
      const TextTheme(
        bodyLarge:  TextStyle(color: AppColors.texteClaire),
        bodyMedium: TextStyle(color: AppColors.texteClaire),
        bodySmall:  TextStyle(color: AppColors.texteGris),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.fondSombre,
      foregroundColor: AppColors.texteClaire,
      elevation: 0,
      titleTextStyle: GoogleFonts.poppins(
        color: AppColors.texteClaire,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    ),
    useMaterial3: true,
  );
}
