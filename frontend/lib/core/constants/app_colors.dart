import 'package:flutter/material.dart';

/// Design System Colors — Sahabat Masjid v1.0
/// Referensi: SRS Section Design System
class AppColors {
  AppColors._();

  // Primary / Header
  static const Color primary = Color(0xFF1F5C4A); // Emerald Green
  static const Color primaryDark = Color(0xFF0A5C36); // Deep Emerald

  // Background
  static const Color background = Color(0xFFF6F8F7);
  static const Color backgroundAlt = Color(0xFFF9F9F6);

  // Alert / Badge
  static const Color warmGold = Color(0xFFD4AF37);
  static const Color amber = Color(0xFFFFE3A0);

  // Neutral
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF5A5A5A);
  static const Color textHint = Color(0xFF9E9E9E);
  static const Color divider = Color(0xFFE0E0E0);
  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF2E7D32);

  // Gradient Welcome Screen
  static const LinearGradient welcomeGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primary, primaryDark],
  );
}