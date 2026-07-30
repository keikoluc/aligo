import 'package:flutter/material.dart';

/// Central color palette for the Aligo logistics platform.
class AppColors {
  AppColors._();

  // Brand identity
  static const Color slate = Color(0xFF0F172A);
  static const Color slateLight = Color(0xFF1E293B);
  static const Color slateLighter = Color(0xFF334155);
  static const Color amber = Color(0xFFF59E0B);
  static const Color amberDark = Color(0xFFB45309);
  static const Color amberLight = Color(0xFFFCD34D);

  // Dashboard accent — the new card-based Home screen's mockup calls
  // specifically for this blue, distinct from the amber/slate brand used
  // by auth/onboarding screens.
  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color primaryBlueDark = Color(0xFF1D4ED8);
  static const Color primaryBlueLight = Color(0xFFDBEAFE);

  // Neutrals
  static const Color white = Color(0xFFFFFFFF);
  static const Color offWhite = Color(0xFFF8FAFC);
  static const Color slateMist = Color(0xFFE2E8F0);
  static const Color slateSteel = Color(0xFF64748B);
  static const Color slateAsh = Color(0xFF94A3B8);

  // Status
  static const Color success = Color(0xFF22C55E);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);
  static const Color violet = Color(0xFF8B5CF6);

  // Surfaces
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color surfaceDark = Color(0xFF1E293B);
  static const Color backgroundDark = Color(0xFF0F172A);
}
