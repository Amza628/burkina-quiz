import 'package:flutter/material.dart';
import 'colors.dart';

/// Fournit des couleurs adaptatives selon le thème actuel (sombre/clair)
class TH {
  static Color fond(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? AppColors.fondSombre : AppColors.fondClairPrimaire;

  static Color carte(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? AppColors.fondCarte : AppColors.fondCarteClaire;

  static Color second(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? AppColors.fondSecond : AppColors.fondSecondClair;

  static Color texte(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? AppColors.texteClaire : AppColors.texteSombre;

  static Color gris(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? AppColors.texteGris : AppColors.texteGrisClair;

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;
}
