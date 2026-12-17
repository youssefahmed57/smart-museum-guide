import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import 'dart:math';
import '../../core/providers/tour_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/glow_button.dart';
import '../../shared/widgets/xp_badge.dart';

class TourCompletionScreen extends StatefulWidget {
  const TourCompletionScreen({super.key});

  @override
  State<TourCompletionScreen> createState() => _TourCompletionScreenState();
}

class _TourCompletionScreenState extends State<TourCompletionScreen>
    with TickerProviderStateMixin {
  late ConfettiController _confettiController;
  late AnimationController _pulseController;

  // Animated counters
  int _displayedArtifacts = 0;
  int _displayedMissions = 0;
  int _displayedXp = 0;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 5));
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    HapticFeedback.heavyImpact();
    _confettiController.play();
    _startCounters();
  }

  void _startCounters() async {
    final tourProvider = Provider.of<TourProvider>(context, listen: false);
    final targetArtifacts = tourProvider.discoveredArtifacts;
    final targetMissions = tourProvider.completedMissions;
    final targetXp = tourProvider.sessionXp;

    await Future.delayed(const Duration(milliseconds: 800));

    // Animate counters
    for (int i = 0; i <= 30; i++) {
      await Future.delayed(const Duration(milliseconds: 30));
      if (mounted) {
        setState(() {
          _displayedArtifacts = ((targetArtifacts / 30) * i).round().clamp(0, targetArtifacts);
          _displayedMissions = ((targetMissions / 30) * i).round().clamp(0, targetMissions);
          _displayedXp = ((targetXp / 30) * i).round().clamp(0, targetXp);
        });
      }
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes % 60;
    if (hours > 0) return '${hours} س ${minutes} د';
    return '${minutes} دقيقة';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: Consumer<TourProvider>(
        builder: (context, tourProvider, _) {
          return Stack(
            children: [
              // الخلفية المتوهجة
              _buildBackground(),

              // الكونفيتي
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirection: pi / 2,
                  maxBlastForce: 20,
                  minBlastForce: 8,
                  emissionFrequency: 0.06,
                  numberOfParticles: 20,
                  gravity: 0.1,
                  colors: const [
                    AppColors.goldPrimary,
                    AppColors.goldLight,
                    Colors.white,
                    Color(0xFFF0D080),
                  ],
                ),
              ),

              // المحتوى الرئيسي
              SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),

                      // الأيقونة المركزية
                      _buildTrophyIcon(),

                      const SizedBox(height: 28),

                      // العنوان
                      Text(
                        '🎉 أحسنت المستكشف! 🎉',
                        style: AppTextStyles.displaySmall.copyWith(color: AppColors.goldPrimary),
                        textAlign: TextAlign.center,
                      ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.3, end: 0),

                      const SizedBox(height: 10),

                      Text(
                        'لقد أتممت جولتك في ${tourProvider.activeMuseumName ?? 'المتحف'} بنجاح!',
                        style: AppTextStyles.bodyLarge,
                        textAlign: TextAlign.center,
                      ).animate().fadeIn(delay: 700.ms),

                      const SizedBox(height: 36),

                      // إحصاءات الجولة
                      _buildStats(tourProvider),

                      const SizedBox(height: 24),

                      // الإنجازات المفتوحة في هذه الجولة
                      if (tourProvider.recentAchievements.isNotEmpty)
                        _buildNewAchievements(tourProvider),

                      const SizedBox(height: 32),

                      // الأزرار
                      GlowButton(
                        text: 'العودة للرئيسية',
                        icon: const Icon(Icons.home_rounded, color: AppColors.bgPrimary, size: 20),
                        onTap: () => Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false),
                      ).animate().fadeIn(delay: 1200.ms).slideY(begin: 0.3, end: 0),

                      const SizedBox(height: 12),

                      GlowButton(
                        text: 'عرض إنجازاتي',
                        isOutlined: true,
                        onTap: () => Navigator.of(context).pushNamedAndRemoveUntil(
                          '/achievements',
                          (r) => r.settings.name == '/home',
                        ),
                      ).animate().fadeIn(delay: 1400.ms),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBackground() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, _) => Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.5,
            colors: [
              AppColors.goldPrimary.withOpacity(0.12 + _pulseController.value * 0.05),
              AppColors.bgPrimary,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrophyIcon() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, _) => Container(
        width: 130,
        height: 130,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppColors.goldGradient,
          boxShadow: [
            BoxShadow(
              color: AppColors.goldPrimary.withOpacity(0.5 + _pulseController.value * 0.3),
              blurRadius: 40 + _pulseController.value * 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: const Center(child: Text('🏆', style: TextStyle(fontSize: 60))),
      ),
    ).animate().scale(duration: 800.ms, curve: Curves.elasticOut);
  }

  Widget _buildStats(TourProvider tourProvider) {
    final duration = tourProvider.tourDuration;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.goldPrimary.withOpacity(0.3)),
        boxShadow: [BoxShadow(color: AppColors.goldGlow, blurRadius: 20)],
      ),
      child: Column(
        children: [
          Text('إحصاءات الجولة', style: AppTextStyles.headlineSmall),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _statCard('🗿', '$_displayedArtifacts', 'قطعة مكتشفة')),
              const SizedBox(width: 12),
              Expanded(child: _statCard('✅', '$_displayedMissions', 'مهمة مكتملة')),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _statCard('⚡', '$_displayedXp XP', 'نقاط مكتسبة')),
              const SizedBox(width: 12),
              Expanded(child: _statCard('⏱️', _formatDuration(duration), 'مدة الجولة')),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 900.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _statCard(String emoji, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(height: 6),
          Text(value, style: AppTextStyles.headlineMedium.copyWith(color: AppColors.goldPrimary)),
          Text(label, style: AppTextStyles.captionText, textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildNewAchievements(TourProvider tourProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('إنجازات جديدة مفتوحة! 🎊', style: AppTextStyles.sectionTitle.copyWith(color: AppColors.goldPrimary)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: tourProvider.recentAchievements.map((title) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: AppColors.goldGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '🏅 $title',
                style: AppTextStyles.labelSmall.copyWith(color: AppColors.bgPrimary),
              ),
            ).animate().scale(curve: Curves.elasticOut);
          }).toList(),
        ),
      ],
    ).animate().fadeIn(delay: 1000.ms);
  }
}
