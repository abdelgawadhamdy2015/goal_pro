import 'package:flutter/material.dart';

/// Tokens from MOB_V2_01 Design System & Theme Spec.
abstract final class AppColors {
  // Brand tokens
  static const obsidian = Color(0xFF040914); // Obsidian
  static const electricMint = Color(0xFF00DC82); // Electric Mint
  static const pitchEmerald = Color(0xFF10B981); // Pitch Emerald
  static const pearl = Color(0xFFF8FAFC); // Editorial Pearl

  // Dark surfaces
  static const navy = Color(0xFF071226);
  static const navyElevated = Color(0xFF0B1630);
  static const darkBorder = Color(0xFF1B2A47);

  // Neutrals
  static const ink = Color(0xFF0F172A);
  static const slate400 = Color(0xFF94A3B8);
  static const slate500 = Color(0xFF64748B);
  static const slate600 = Color(0xFF475569);
  static const lightBorder = Color(0xFFE2E8F0);
  static const lightBorderStrong = Color(0xFFCBD5E1);

  // Semantic (badges / inputs)
  static const error = Color(0xFFE5484D);
  static const errorBg = Color(0xFFFEF2F2);
  static const errorBadgeBg = Color(0xFFFEE2E2);
  static const errorBadgeText = Color(0xFFDC2626);
  static const warning = Color(0xFFF59E0B);
  static const warningText = Color(0xFFB45309);
  static const warningBg = Color(0xFFFEF3C7);
  static const successText = Color(0xFF059669);
  static const successBg = Color(0xFFD1FAE5);
  static const info = Color(0xFF2563EB);
  static const infoBg = Color(0xFFDBEAFE);
}
