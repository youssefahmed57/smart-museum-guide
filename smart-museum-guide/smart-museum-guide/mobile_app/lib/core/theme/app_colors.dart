import 'package:flutter/material.dart';

class AppColors {
  // ═══════════════════════════════════════════
  // Core Brand — Gold Luxury Palette
  // ═══════════════════════════════════════════
  static const Color goldPrimary = Color(0xFFC9A84C);
  static const Color goldLight = Color(0xFFF0D080);
  static const Color goldDark = Color(0xFF8B6914);
  static const Color goldGlow = Color(0x40C9A84C);
  static const Color goldSoft = Color(0x20C9A84C);

  // ═══════════════════════════════════════════
  // Backgrounds — Deep Dark Cinematic
  // ═══════════════════════════════════════════
  static const Color bgPrimary = Color(0xFF080810);
  static const Color bgSecondary = Color(0xFF0E0E1A);
  static const Color bgCard = Color(0xFF141420);
  static const Color bgSurface = Color(0xFF1A1A28);
  static const Color bgElevated = Color(0xFF20202E);

  // ═══════════════════════════════════════════
  // Text Colors
  // ═══════════════════════════════════════════
  static const Color textPrimary = Color(0xFFF5F5F0);
  static const Color textSecondary = Color(0xFFB0B0C0);
  static const Color textHint = Color(0xFF606070);
  static const Color textGold = Color(0xFFC9A84C);
  static const Color textMuted = Color(0xFF505060);

  // ═══════════════════════════════════════════
  // Accents & Semantic Colors
  // ═══════════════════════════════════════════
  static const Color accentBlue = Color(0xFF1E3A5F);
  static const Color accentTeal = Color(0xFF0D7377);
  static const Color success = Color(0xFF2ECC71);
  static const Color warning = Color(0xFFF39C12);
  static const Color error = Color(0xFFE74C3C);
  static const Color info = Color(0xFF3498DB);

  // ═══════════════════════════════════════════
  // Gradients
  // ═══════════════════════════════════════════
  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFC9A84C), Color(0xFFF0D080), Color(0xFFC9A84C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF080810), Color(0xFF141420)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Colors.transparent, Color(0xCC080810)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: [0.3, 1.0],
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF1A1A28), Color(0xFF12121E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient splashGradient = LinearGradient(
    colors: [Color(0xFF080810), Color(0xFF0E0E1A), Color(0xFF141420)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ═══════════════════════════════════════════
  // Glass / Frosted
  // ═══════════════════════════════════════════
  static const Color glassWhite = Color(0x10FFFFFF);
  static const Color glassDark = Color(0x80080810);
  static const Color glassBorder = Color(0x30FFFFFF);
  static const Color glassGold = Color(0x20C9A84C);

  // ═══════════════════════════════════════════
  // Special Effects
  // ═══════════════════════════════════════════
  static const Color shimmerBase = Color(0xFF1A1A28);
  static const Color shimmerHighlight = Color(0xFF252535);
  static const Color divider = Color(0xFF252535);
  static const Color iconDefault = Color(0xFF7070A0);
  static const Color activeNav = Color(0xFFC9A84C);
  static const Color inactiveNav = Color(0xFF404055);
}
