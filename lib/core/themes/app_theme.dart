import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

/// App theme optimized for elderly users with high contrast and large elements
class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,

      // Color scheme with high contrast
      colorScheme: const ColorScheme.light(
        primary: Color(AppConstants.primaryColorValue),
        secondary: Color(AppConstants.secondaryColorValue),
        error: Color(AppConstants.dangerColorValue),
        surface: Color(AppConstants.backgroundColorValue),
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onError: Colors.white,
        onSurface: Color(AppConstants.textColorValue),
      ),

      // Typography with large, bold fonts
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: AppConstants.massiveFontSize,
          fontWeight: FontWeight.bold,
          color: Color(AppConstants.textColorValue),
        ),
        displayMedium: TextStyle(
          fontSize: AppConstants.hugeFontSize,
          fontWeight: FontWeight.bold,
          color: Color(AppConstants.textColorValue),
        ),
        headlineLarge: TextStyle(
          fontSize: AppConstants.largeFontSize,
          fontWeight: FontWeight.bold,
          color: Color(AppConstants.textColorValue),
        ),
        bodyLarge: TextStyle(
          fontSize: AppConstants.largeFontSize,
          fontWeight: FontWeight.w600,
          color: Color(AppConstants.textColorValue),
        ),
        bodyMedium: TextStyle(
          fontSize: 24.0,
          fontWeight: FontWeight.w500,
          color: Color(AppConstants.textColorValue),
        ),
      ),

      // Elevated button theme for big buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(
            AppConstants.bigButtonSize,
            AppConstants.bigButtonSize,
          ),
          padding: const EdgeInsets.all(16.0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          elevation: 4.0,
        ),
      ),

      // Icon theme for larger icons
      iconTheme: const IconThemeData(
        size: 32.0,
        color: Color(AppConstants.textColorValue),
      ),

      // Card theme for better visibility
      cardTheme: const CardThemeData(
        elevation: 6.0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16.0)),
        ),
        margin: EdgeInsets.all(8.0),
      ),
    );
  }

  static ThemeData get highContrastTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,

      colorScheme: const ColorScheme.light(
        primary: Colors.black,
        secondary: Colors.black,
        error: Color(AppConstants.dangerColorValue),
        surface: Colors.white,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onError: Colors.white,
        onSurface: Colors.black,
      ),

      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: AppConstants.massiveFontSize,
          fontWeight: FontWeight.w900,
          color: Colors.black,
        ),
        displayMedium: TextStyle(
          fontSize: AppConstants.hugeFontSize,
          fontWeight: FontWeight.w900,
          color: Colors.black,
        ),
        headlineLarge: TextStyle(
          fontSize: AppConstants.largeFontSize,
          fontWeight: FontWeight.w900,
          color: Colors.black,
        ),
        bodyLarge: TextStyle(
          fontSize: AppConstants.largeFontSize,
          fontWeight: FontWeight.w800,
          color: Colors.black,
        ),
        bodyMedium: TextStyle(
          fontSize: 24.0,
          fontWeight: FontWeight.w700,
          color: Colors.black,
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(
            AppConstants.bigButtonSize,
            AppConstants.bigButtonSize,
          ),
          padding: const EdgeInsets.all(16.0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
            side: const BorderSide(color: Colors.black, width: 3.0),
          ),
          elevation: 0.0,
        ),
      ),

      iconTheme: const IconThemeData(size: 32.0, color: Colors.black),

      cardTheme: const CardThemeData(
        elevation: 0.0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16.0)),
          side: BorderSide(color: Colors.black, width: 2.0),
        ),
        margin: EdgeInsets.all(8.0),
      ),
    );
  }

  // Custom colors for specific use cases
  static const Color callButtonColor = Color(0xFF4CAF50); // Green
  static const Color endCallButtonColor = Color(0xFFF44336); // Red
  static const Color sosButtonColor = Color(0xFFD32F2F); // Dark Red
  static const Color dialPadButtonColor = Color(0xFFF5F5F5); // Light Gray
}
