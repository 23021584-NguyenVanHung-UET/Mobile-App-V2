import 'package:flutter/material.dart';

abstract final class AppColors {
  // ── Surfaces ──────────────────────────────────────────────────────
  static const canvas = Color(0xFF0A0F1E);
  static const surface = Color(0xFF0F1729);
  static const surfaceHigh = Color(0xFF16203A);

  // ── Brand ─────────────────────────────────────────────────────────
  static const navy = Color(0xFF1E3A8A);
  static const primary = Color(0xFF3B82F6);
  static const cyan = Color(0xFF38BDF8);

  // ── Text ──────────────────────────────────────────────────────────
  static const textPrimary = Color(0xFFE8EDF7);
  static const textSecond = Color(0xFF94A3B8);
  static const textMuted = Color(0xFF5B6B85);

  // ── Severity ──────────────────────────────────────────────────────
  static const critical = Color(0xFFF43F5E);
  static const high = Color(0xFFFB923C);
  static const medium = Color(0xFFFBBF24);
  static const low = Color(0xFF38BDF8);
  static const healthy = Color(0xFF34D399);

  // ── Glass tokens ──────────────────────────────────────────────────
  static final glassFill = Colors.white.withValues(alpha: 0.06);
  static final glassBorder = Colors.white.withValues(alpha: 0.16);
}
