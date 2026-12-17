import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ═══════════════════════════════
  // Primary Palette — Dark Luxury
  // ═══════════════════════════════
  static const Color background     = Color(0xFF0A0A0F);
  static const Color surface        = Color(0xFF12121A);
  static const Color surfaceElevated= Color(0xFF1A1A26);
  static const Color cardBackground = Color(0xFF16161F);

  // ═══════════════════════════════
  // Gold Accents
  // ═══════════════════════════════
  static const Color gold           = Color(0xFFD4AF37);
  static const Color goldLight      = Color(0xFFF0D060);
  static const Color goldDark       = Color(0xFFA08020);
  static const Color goldGlow       = Color(0x40D4AF37);
  static const Color goldSubtle     = Color(0x20D4AF37);

  // ═══════════════════════════════
  // Text Colors
  // ═══════════════════════════════
  static const Color textPrimary    = Color(0xFFF5F5F0);
  static const Color textSecondary  = Color(0xFFB0A88A);
  static const Color textMuted      = Color(0xFF6B6355);
  static const Color textGold       = Color(0xFFD4AF37);

  // ═══════════════════════════════
  // Semantic Colors
  // ═══════════════════════════════
  static const Color success        = Color(0xFF2ECC71);
  static const Color successGlow    = Color(0x302ECC71);
  static const Color warning        = Color(0xFFF39C12);
  static const Color error          = Color(0xFFE74C3C);
  static const Color errorGlow      = Color(0x30E74C3C);
  static const Color info           = Color(0xFF3498DB);

  // ═══════════════════════════════
  // Category Colors
  // ═══════════════════════════════
  static const Color pharaonic      = Color(0xFFB8860B);
  static const Color islamic        = Color(0xFF006400);
  static const Color roman          = Color(0xFF8B0000);
  static const Color coptic         = Color(0xFF4B0082);

  // ═══════════════════════════════
  // Gradients
  // ═══════════════════════════════
  static const LinearGradient darkGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A0A0F), Color(0xFF12121A), Color(0xFF0D0D15)],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD4AF37), Color(0xFFF0D060), Color(0xFFA08020)],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x00000000), Color(0x80000000), Color(0xE0000000)],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E1E2E), Color(0xFF12121A)],
  );

  static const LinearGradient glassGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x25FFFFFF), Color(0x10FFFFFF)],
  );

  // Splash / Glow
  static const Color splashGlow     = Color(0x60D4AF37);
  static const Color nfcGlow        = Color(0x6000BFFF);
  static const Color xpGlow         = Color(0x602ECC71);

  // Dividers & Borders
  static const Color divider        = Color(0x20D4AF37);
  static const Color border         = Color(0x30D4AF37);
  static const Color borderSubtle   = Color(0x15D4AF37);

  // Status colors
  static const Color statusActive   = Color(0xFF2ECC71);
  static const Color statusExpired  = Color(0xFF888888);
  static const Color statusCancelled= Color(0xFFE74C3C);
  static const Color statusPending  = Color(0xFFF39C12);
}
