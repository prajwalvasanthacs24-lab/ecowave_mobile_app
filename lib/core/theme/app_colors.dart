import 'package:flutter/material.dart';

/// Ecowave color palette — green eco theme with modern accents.
class AppColors {
  AppColors._();

  // ── Primary Greens ──
  static const Color primary = Color(0xFF2D6A4F);
  static const Color primaryLight = Color(0xFF52B788);
  static const Color primaryLighter = Color(0xFF95D5B2);
  static const Color primaryLightest = Color(0xFFD8F3DC);

  // ── Secondary / Accent ──
  static const Color accent = Color(0xFF40916C);
  static const Color accentLight = Color(0xFF74C69D);

  // ── Neutrals ──
  static const Color background = Color(0xFFF8F9FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F3F5);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color divider = Color(0xFFE9ECEF);

  // ── Text ──
  static const Color textPrimary = Color(0xFF212529);
  static const Color textSecondary = Color(0xFF6C757D);
  static const Color textTertiary = Color(0xFFADB5BD);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // ── Semantic ──
  static const Color success = Color(0xFF2D6A4F);
  static const Color warning = Color(0xFFF4A261);
  static const Color error = Color(0xFFE63946);
  static const Color info = Color(0xFF457B9D);

  // ── Eco indicators ──
  static const Color ecoGreen = Color(0xFF52B788);
  static const Color ecoLeaf = Color(0xFF40916C);
  static const Color co2Badge = Color(0xFF1B4332);

  // ── Gradient definitions ──
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient ecoGradient = LinearGradient(
    colors: [Color(0xFF1B4332), Color(0xFF2D6A4F), Color(0xFF52B788)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFFD8F3DC), Color(0xFFB7E4C7)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Shadows ──
  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: primary.withValues(alpha: 0.08),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> get softShadow => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.05),
      blurRadius: 12,
      offset: const Offset(0, 2),
    ),
  ];
}
