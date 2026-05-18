import 'package:flutter/material.dart';

/// Curated color palette for the Daily Personal Calendar.
/// Premium light-mode design with clean, airy aesthetics.
class AppColors {
  AppColors._();

  // ── Base ──
  static const Color background = Color(0xFFF8F9FC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceLight = Color(0xFFF1F3F8);
  static const Color surfaceBorder = Color(0xFFE2E6EF);

  // ── Glass ──
  static const Color glass = Color(0x0A000000); // 4% black
  static const Color glassBorder = Color(0x14000000); // 8% black

  // ── Primary gradient ──
  static const Color primaryStart = Color(0xFF6C63FF);
  static const Color primaryEnd = Color(0xFFA78BFA);
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryStart, primaryEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Accent gradient ──
  static const Color accentStart = Color(0xFF3B82F6);
  static const Color accentEnd = Color(0xFF06B6D4);
  static const LinearGradient accentGradient = LinearGradient(
    colors: [accentStart, accentEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Status colors ──
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // ── Priority colors ──
  static const Color priorityLow = Color(0xFF9CA3AF);
  static const Color priorityMedium = Color(0xFF3B82F6);
  static const Color priorityHigh = Color(0xFFF59E0B);
  static const Color priorityUrgent = Color(0xFFEF4444);

  // ── Text ──
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);

  /// Get priority color by level (1-4).
  static Color priorityColor(int priority) {
    switch (priority) {
      case 1:
        return priorityLow;
      case 3:
        return priorityHigh;
      case 4:
        return priorityUrgent;
      default:
        return priorityMedium;
    }
  }

  /// Get status color.
  static Color statusColor(String status) {
    switch (status) {
      case 'done':
        return success;
      case 'in_progress':
        return warning;
      case 'cancelled':
        return danger;
      default:
        return textSecondary;
    }
  }
}
