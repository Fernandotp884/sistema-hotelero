import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF4A148C);
  static const primaryLight = Color(0xFF7C43BD);
  static const secondary = Color(0xFF00BCD4);
  static const tertiary = Color(0xFF00897B); // <-- AGREGA ESTA LÍNEA
  static const secondaryLight = Color(0xFF4DD0E1);
  static const accent = Color(0xFFFF7043);
  static const background = Color(0xFFF8F9FD);
  static const surface = Colors.white;
  static const success = Color(0xFF43A047);
  static const warning = Color(0xFFFFB300);
  static const danger = Color(0xFFE53935);
  static const info = Color(0xFF1E88E5);
  static const textPrimary = Color(0xFF1A1A2E);
  static const textSecondary = Color(0xFF6B7280);

  static const primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryLight],
  );
  static const secondaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [secondary, secondaryLight],
  );
  static const accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accent, Color(0xFFFF8A65)],
  );
}
