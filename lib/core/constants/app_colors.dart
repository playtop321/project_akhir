import 'package:flutter/material.dart';

class AppColors {
  // Primary & Secondary from specifications
  static const Color primary = Color(0xFF142D4E); // Navy Blue
  static const Color primaryLight = Color(0xFF1F4068);
  static const Color primaryDark = Color(0xFF0F1E33);
  static const Color secondary = Color(0xFF3478F6); // Blue
  static const Color secondaryLight = Color(0xFF5B93F8);
  static const Color secondarySoft = Color(0xFFEBF2FE);

  // Backgrounds & Surface
  static const Color background = Color(0xFFF5F7FB);
  static const Color card = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color divider = Color(0xFFE2E8F0);
  static const Color border = Color(0xFFE5E9F2);

  // Functional / Status
  static const Color success = Color(0xFF22A06B); // Green
  static const Color successLight = Color(0xFFE8F7F0);
  static const Color warning = Color(0xFFF59E0B); // Orange
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color danger = Color(0xFFE5484D); // Red
  static const Color dangerLight = Color(0xFFFFECEE);
  static const Color info = Color(0xFF0284C7);
  static const Color infoLight = Color(0xFFE0F2FE);

  // Text
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color textLight = Color(0xFFFFFFFF);

  // Accent Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF142D4E), Color(0xFF1F4068)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient blueGradient = LinearGradient(
    colors: [Color(0xFF3478F6), Color(0xFF1D55C7)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFF8FAFC)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

