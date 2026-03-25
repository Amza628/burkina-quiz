import 'package:flutter/material.dart';

class AppColors {
  // Palette principale
  static const primary       = Color(0xFF1a5f4a);
  static const primaryLight  = Color(0xFF2d8b6e);
  static const primaryDark   = Color(0xFF0d3d2e);
  static const secondary     = Color(0xFFc9a227);
  static const secondaryLight= Color(0xFFe6c547);
  static const success       = Color(0xFF2e7d32);
  static const error         = Color(0xFFc62828);
  static const moyen         = Color(0xFFc9a227);

  // Light mode
  static const fondClairPrimaire = Color(0xFFf8f9fa);
  static const fondCarteClaire   = Color(0xFFffffff);
  static const fondSecondClair   = Color(0xFFe0e0e0);
  static const texteSombre       = Color(0xFF1a1a1a);
  static const texteGrisClair    = Color(0xFF4a4a4a);

  // Dark mode
  static const fondSombre   = Color(0xFF0f172a);
  static const fondCarte    = Color(0xFF1e293b);
  static const fondSecond   = Color(0xFF334155);
  static const texteClaire  = Color(0xFFf1f5f9);
  static const texteGris    = Color(0xFF94a3b8);
  static const primaryDark2 = Color(0xFF4ade80);
  static const secondaryDark= Color(0xFFfbbf24);

  // Alias compatibilite
  static const jaune = secondary;
  static const vert  = primary;
  static const rouge = error;
  static const rdp   = Color(0xFFFF6F00);
  static const rpp   = Color(0xFF1565C0);

  // Alias anciens ecrans quiz
  static const facile    = success;
  static const difficile = error;
}