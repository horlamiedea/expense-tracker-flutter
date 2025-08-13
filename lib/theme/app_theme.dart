import 'package:flutter/material.dart';

class AppTheme {
  static final Color _primaryColor = Colors.amber.shade700;
  static const Color _scaffoldBackgroundColor = Color(0xFF121212);
  static const Color _cardColor = Color(0xFF1E1E1E);

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: _primaryColor,
      scaffoldBackgroundColor: _scaffoldBackgroundColor,
      
      colorScheme: ColorScheme.dark(
        primary: _primaryColor,
        secondary: _primaryColor,
        surface: _cardColor,
        onSurface: Colors.white,
      ),

      cardTheme: const CardThemeData(
        color: _cardColor,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: _scaffoldBackgroundColor,
        elevation: 0,
        centerTitle: true,
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: _primaryColor,
        foregroundColor: Colors.black,
      ),

      useMaterial3: true,
    );
  }

  // You can define a light theme here as well if needed
  static ThemeData get lightTheme {
     return ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        cardTheme: const CardThemeData(
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
      );
  }
}