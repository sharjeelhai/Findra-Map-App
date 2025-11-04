import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF1E88E5);
  static const Color primaryDark = Color(0xFF1565C0);
  static const Color primaryLight = Color(0xFF64B5F6);

  static const Color accent = Color(0xFF00BCD4);
  static const Color accentDark = Color(0xFF0097A7);
  static const Color accentLight = Color(0xFF4DD0E1);

  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Colors.white;
  static const Color surfaceDark = Color(0xFF424242);

  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textHint = Color(0xFFBDBDBD);
  static const Color textWhite = Colors.white;

  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFC107);
  static const Color error = Color(0xFFF44336);
  static const Color info = Color(0xFF2196F3);

  static const Color markerDefault = Color(0xFFE91E63);
  static const Color markerUser = Color(0xFFFF5722);
  static const Color markerFavorite = Color(0xFFFFD700);
  static const Color routeLine = Color(0xFF2196F3);

  static const List<Color> primaryGradient = [
    Color(0xFF1E88E5),
    Color(0xFF1565C0),
  ];

  static const List<Color> accentGradient = [
    Color(0xFF00BCD4),
    Color(0xFF0097A7),
  ];

  // ignore: deprecated_member_use
  static Color shadowLight = Colors.black.withOpacity(0.1);
  // ignore: deprecated_member_use
  static Color shadowMedium = Colors.black.withOpacity(0.2);
  // ignore: deprecated_member_use
  static Color shadowDark = Colors.black.withOpacity(0.3);
}
