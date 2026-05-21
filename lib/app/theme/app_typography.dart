import 'package:flutter/material.dart';

abstract final class AppTypography {
  static const String fontFamily = 'System';

  static TextTheme textTheme(Color textColor) {
    return TextTheme(
      displayMedium: TextStyle(
        color: textColor,
        fontSize: 48,
        fontWeight: FontWeight.w700,
        height: 1.04,
      ),
      displaySmall: TextStyle(
        color: textColor,
        fontSize: 40,
        fontWeight: FontWeight.w700,
        height: 1.08,
      ),
      headlineSmall: TextStyle(
        color: textColor,
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 1.18,
      ),
      titleLarge: TextStyle(
        color: textColor,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.2,
      ),
      titleMedium: TextStyle(
        color: textColor,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.25,
      ),
      titleSmall: TextStyle(
        color: textColor,
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 1.25,
      ),
      bodyLarge: TextStyle(
        color: textColor,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.45,
      ),
      bodyMedium: TextStyle(
        color: textColor,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.4,
      ),
      labelLarge: TextStyle(
        color: textColor,
        fontSize: 15,
        fontWeight: FontWeight.w700,
        height: 1.2,
      ),
    );
  }
}
