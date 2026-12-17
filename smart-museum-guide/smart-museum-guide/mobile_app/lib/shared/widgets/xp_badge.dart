import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// شارة نقاط الخبرة XP
class XpBadge extends StatelessWidget {
  final int xp;
  final bool showPlus;
  final double fontSize;

  const XpBadge({
    super.key,
    required this.xp,
    this.showPlus = false,
    this.fontSize = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        gradient: AppColors.goldGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.goldGlow,
            blurRadius: 10,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('⚡', style: TextStyle(fontSize: fontSize - 1)),
          const SizedBox(width: 3),
          Text(
            '${showPlus ? '+' : ''}$xp XP',
            style: GoogleFonts.cairo(
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              color: AppColors.bgPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// مستوى المستكشف
class LevelBadge extends StatelessWidget {
  final int level;
  final String title;

  const LevelBadge({
    super.key,
    required this.level,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.goldSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.goldPrimary.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🏅', style: TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'المستوى $level',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.goldLight,
                ),
              ),
              Text(
                title,
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.goldPrimary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// شارة إنجاز
class AchievementBadge extends StatelessWidget {
  final String icon;
  final String title;
  final bool isUnlocked;
  final double size;

  const AchievementBadge({
    super.key,
    required this.icon,
    required this.title,
    required this.isUnlocked,
    this.size = 60,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: isUnlocked ? AppColors.goldGradient : null,
            color: isUnlocked ? null : AppColors.bgSurface,
            border: Border.all(
              color: isUnlocked ? AppColors.goldPrimary : AppColors.divider,
              width: isUnlocked ? 2 : 1,
            ),
            boxShadow: isUnlocked
                ? [
                    BoxShadow(
                      color: AppColors.goldGlow,
                      blurRadius: 15,
                      spreadRadius: 1,
                    )
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              icon,
              style: TextStyle(
                fontSize: size * 0.4,
                color: isUnlocked ? null : Colors.transparent,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: size + 10,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.captionText.copyWith(
              color: isUnlocked ? AppColors.textPrimary : AppColors.textHint,
              fontSize: 10,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
