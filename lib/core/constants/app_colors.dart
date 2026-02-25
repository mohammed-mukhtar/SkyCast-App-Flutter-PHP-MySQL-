import 'package:flutter/material.dart';

class AppColors {
  // Primary
  static const Color primaryDark = Color(0xFF0A192F);
  static const Color primaryDarkBlue = Color(0xFF0F2027); // Gradient end?

  // Accents
  static const Color accentAmber = Color(0xFFFFBF00);
  static const Color accentBlue = Color(0xFF00A3FF);

  // Secondary
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textWhite70 = Color(0xB3FFFFFF);
  static const Color textWhite50 = Color(0x80FFFFFF);
  static const Color textLightGrey = Color(0xFFAAAAAA);

  // Glass
  static const Color glassBorder = Color(0x1AFFFFFF); // Corrected hex
  static const Color glassBackground = Color(0x1AFFFFFF);

  static const LinearGradient deepNavyGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF0A192F),
      Color(0xFF000000), // Black-blue
    ],
  );

  static const List<BoxShadow> amberGlow = [
    BoxShadow(color: Color(0x66FFBF00), blurRadius: 10, spreadRadius: 1),
  ];

  // Status Colors
  static const Color error = Color(0xFFE53935);
  static const Color success = Color(0xFF43A047);
  static const Color warning = Color(0xFFFFB300);
  static const Color info = Color(0xFF1E88E5);

  // Light Mode Palette
  static const Color lightBackground = Color(0xFFF7FAFC);
  static const Color lightMainText = Color(0xFF1A202C);
  static const Color lightSecondaryText = Color(0xFF718096);
  static const Color lightInputBg = Color(0xFFFFFFFF);
  static const Color lightInputBorder = Color(0xFFE2E8F0);
  static const Color lightInputHint = Color(0xFFA0AEC0);
  static const Color lightFieldFill = Color(0xFFF1F5F9);
  static const Color lightPrimaryButton = Color(0xFF1E88E5);
  static const Color lightSecondaryButton = Color(0xFFFFC107);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightShadow = Color(0x20000000);
  static const Color lightDivider = Color(0xFFE2E8F0);
  static const Color lightNavBar = Color(0xFF1E88E5);
  static const Color lightError = Color(0xFFE53935);
  static const Color lightSuccess = Color(0xFF43A047);
}
