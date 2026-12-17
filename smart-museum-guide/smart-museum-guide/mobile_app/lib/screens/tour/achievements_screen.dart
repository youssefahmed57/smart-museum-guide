import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/providers/tour_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/glow_button.dart';
import '../../shared/widgets/xp_badge.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: Text('الإنجازات', style: AppTextStyles.headlineLarge),
        automaticallyImplyLeading: false,
      ),
      body: Consumer<TourProvider>(
        builder: (context, tourProvider, _) {
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildLevelCard(tourProvider)),
              SliverToBoxAdapter(child: _buildXpProgress(tourProvider)),
              SliverToBoxAdapter(child: _buildUnlockedSection(tourProvider)),
              SliverToBoxAdapter(child: _buildLockedSection(tourProvider)),
              const SliverToBoxAdapter(child: SizedBox(height: 30)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLevelCard(TourProvider tourProvider) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1A1408), Color(0xFF0E0E1A)],
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.goldPrimary.withOpacity(0.4), width: 1.5),
          boxShadow: [BoxShadow(color: AppColors.goldGlow, blurRadius: 25, spreadRadius: 0)],
        ),
        child: Row(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.goldGradient,
                boxShadow: [BoxShadow(color: AppColors.goldGlow, blurRadius: 20)],
              ),
              child: Center(
                child: Text(
                  '${tourProvider.level}',
                  style: AppTextStyles.displayMedium.copyWith(color: AppColors.bgPrimary),
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('المستكشف', style: AppTextStyles.captionText.copyWith(color: AppColors.goldLight)),
                  Text(tourProvider.levelTitle, style: AppTextStyles.headlineMedium),
                  const SizedBox(height: 4),
                  Text('${tourProvider.totalXp} XP إجمالي', style: AppTextStyles.bodySmall.copyWith(color: AppColors.goldPrimary)),
                ],
              ),
            ),
          ],
        ),
      ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.1, end: 0),
    );
  }

  Widget _buildXpProgress(TourProvider tourProvider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('التقدم للمستوى التالي', style: AppTextStyles.bodySmall),
                Text('${(tourProvider.levelProgress * 100).toInt()}%', style: AppTextStyles.labelSmall.copyWith(color: AppColors.goldPrimary)),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: tourProvider.levelProgress,
                backgroundColor: AppColors.divider,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.goldPrimary),
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${tourProvider.totalXp} XP', style: AppTextStyles.captionText),
                Text('${tourProvider.xpForNextLevel} XP', style: AppTextStyles.captionText),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnlockedSection(TourProvider tourProvider) {
    final unlocked = tourProvider.unlockedAchievements;
    if (unlocked.isEmpty) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('الإنجازات المفتوحة', style: AppTextStyles.sectionTitle),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  gradient: AppColors.goldGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text('${unlocked.length}', style: AppTextStyles.badgeText),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...unlocked.asMap().entries.map((e) {
            final achievement = e.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1A1408), AppColors.bgCard],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.goldPrimary.withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: AppColors.goldGradient,
                      shape: BoxShape.circle,
                    ),
                    child: Center(child: Text(achievement.icon, style: const TextStyle(fontSize: 24))),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(achievement.title, style: AppTextStyles.labelLarge),
                        Text(achievement.description, style: AppTextStyles.captionText),
                      ],
                    ),
                  ),
                  XpBadge(xp: achievement.xpReward),
                ],
              ),
            ).animate().fadeIn(delay: Duration(milliseconds: e.key * 100));
          }),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildLockedSection(TourProvider tourProvider) {
    final locked = tourProvider.achievements.where((a) => !a.isUnlocked).toList();
    if (locked.isEmpty) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('إنجازات مقفلة', style: AppTextStyles.sectionTitle.copyWith(color: AppColors.textHint)),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.85,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: locked.length,
            itemBuilder: (context, index) {
              final a = locked[index];
              return AchievementBadge(icon: a.icon, title: a.title, isUnlocked: false)
                  .animate().fadeIn(delay: Duration(milliseconds: index * 60));
            },
          ),
        ],
      ),
    );
  }
}
