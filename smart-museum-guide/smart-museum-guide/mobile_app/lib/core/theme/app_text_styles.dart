import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  // ═══════════════════════════════════════════
  // Display — Cairo (عناوين رئيسية فاخرة)
  // ═══════════════════════════════════════════
  static TextStyle get displayLarge => GoogleFonts.cairo(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: -0.5,
        height: 1.3,
      );

  static TextStyle get displayMedium => GoogleFonts.cairo(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: -0.3,
        height: 1.35,
      );

  static TextStyle get displaySmall => GoogleFonts.cairo(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        height: 1.4,
      );

  // ═══════════════════════════════════════════
  // Headlines — Cairo
  // ═══════════════════════════════════════════
  static TextStyle get headlineLarge => GoogleFonts.cairo(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        height: 1.4,
      );

  static TextStyle get headlineMedium => GoogleFonts.cairo(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        height: 1.4,
      );

  static TextStyle get headlineSmall => GoogleFonts.cairo(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        height: 1.45,
      );

  // ═══════════════════════════════════════════
  // Body — Tajawal (نصوص وصفية)
  // ═══════════════════════════════════════════
  static TextStyle get bodyLarge => GoogleFonts.tajawal(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
        height: 1.6,
      );

  static TextStyle get bodyMedium => GoogleFonts.tajawal(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
        height: 1.6,
      );

  static TextStyle get bodySmall => GoogleFonts.tajawal(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.textHint,
        height: 1.5,
      );

  // ═══════════════════════════════════════════
  // Labels — Cairo (أزرار وعناصر)
  // ═══════════════════════════════════════════
  static TextStyle get labelLarge => GoogleFonts.cairo(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        letterSpacing: 0.3,
      );

  static TextStyle get labelMedium => GoogleFonts.cairo(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
        letterSpacing: 0.2,
      );

  static TextStyle get labelSmall => GoogleFonts.cairo(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: AppColors.textHint,
        letterSpacing: 0.3,
      );

  // ═══════════════════════════════════════════
  // Special — Gold Cinematic
  // ═══════════════════════════════════════════
  static TextStyle get goldTitle => GoogleFonts.cairo(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: AppColors.goldPrimary,
        letterSpacing: 0.5,
        height: 1.3,
      );

  static TextStyle get goldSubtitle => GoogleFonts.cairo(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.goldLight,
        letterSpacing: 1.2,
        height: 1.5,
      );

  static TextStyle get splashTitle => GoogleFonts.cairo(
        fontSize: 36,
        fontWeight: FontWeight.w800,
        color: AppColors.goldPrimary,
        letterSpacing: 1.0,
        shadows: [
          Shadow(
            color: AppColors.goldGlow,
            blurRadius: 20,
          ),
        ],
      );

  static TextStyle get buttonText => GoogleFonts.cairo(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      );

  static TextStyle get captionText => GoogleFonts.tajawal(
        fontSize: 11,
        fontWeight: FontWeight.w400,
        color: AppColors.textHint,
        letterSpacing: 0.2,
      );

  static TextStyle get xpText => GoogleFonts.cairo(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.goldPrimary,
        letterSpacing: 0.5,
      );

  static TextStyle get badgeText => GoogleFonts.cairo(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: Colors.white,
        letterSpacing: 0.3,
      );

  static TextStyle get navLabel => GoogleFonts.cairo(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      );

  static TextStyle get priceText => GoogleFonts.cairo(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: AppColors.goldPrimary,
        letterSpacing: 0.3,
      );

  static TextStyle get sectionTitle => GoogleFonts.cairo(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        height: 1.3,
      );
}
