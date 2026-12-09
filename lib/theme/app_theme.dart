import 'package:flutter/material.dart';

import 'app_couleurs.dart';

// Thème général de l'application
class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppCouleurs.fond,
      colorScheme: ColorScheme.fromSeed(seedColor: AppCouleurs.violet),
      appBarTheme: AppBarTheme(
        backgroundColor: AppCouleurs.fond,
        foregroundColor: AppCouleurs.texte,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppCouleurs.violet,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
