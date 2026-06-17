import 'package:flutter/material.dart';

/// Curated color palette for the Momentum app.
/// Uses semantic naming for consistent theming across light/dark modes.
class AppColors {
  AppColors._();

  // ── Primary Seed ──────────────────────────────────────────────────────
  static const Color primarySeed = Color(0xFF4F46E5); // Indigo 600

  // ── Habit Category Colors ─────────────────────────────────────────────
  static const List<Color> habitColors = [
    Color(0xFF4F46E5), // Indigo
    Color(0xFF7C3AED), // Violet
    Color(0xFFDB2777), // Pink
    Color(0xFFDC2626), // Red
    Color(0xFFEA580C), // Orange
    Color(0xFFF59E0B), // Amber
    Color(0xFF16A34A), // Green
    Color(0xFF0D9488), // Teal
    Color(0xFF0284C7), // Sky
    Color(0xFF2563EB), // Blue
    Color(0xFF7C3AED), // Purple
    Color(0xFF64748B), // Slate
  ];

  // ── Chart Colors ──────────────────────────────────────────────────────
  static const Color chartPrimary = Color(0xFF4F46E5);
  static const Color chartSecondary = Color(0xFF10B981);
  static const Color chartTertiary = Color(0xFFF59E0B);
  static const Color chartQuaternary = Color(0xFFEC4899);

  // ── Semantic Colors ───────────────────────────────────────────────────
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // ── Streak / Gamification ─────────────────────────────────────────────
  static const Color streakFire = Color(0xFFF97316);
  static const Color streakGold = Color(0xFFEAB308);

  // ── Calendar Heatmap ──────────────────────────────────────────────────
  static const List<Color> heatmapLight = [
    Color(0xFFF1F5F9), // None
    Color(0xFFC7D2FE), // Low
    Color(0xFF818CF8), // Medium
    Color(0xFF4F46E5), // High
    Color(0xFF3730A3), // Full
  ];

  static const List<Color> heatmapDark = [
    Color(0xFF1E293B), // None
    Color(0xFF312E81), // Low
    Color(0xFF4338CA), // Medium
    Color(0xFF6366F1), // High
    Color(0xFF818CF8), // Full
  ];
}
