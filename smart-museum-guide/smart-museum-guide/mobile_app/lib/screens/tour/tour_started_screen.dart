import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/providers/tour_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_provider.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/glow_button.dart';

class TourStartedScreen extends StatefulWidget {
  final String museumId;
  final String museumName;

  const TourStartedScreen({
    super.key,
    required this.museumId,
    required this.museumName,
  });

  @override
  State<TourStartedScreen> createState() => _TourStartedScreenState();
}

class _TourStartedScreenState extends State<TourStartedScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _particleController;
  bool _showContent = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();

    // Haptic feedback
    HapticFeedback.heavyImpact();

    // Show content after delay
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _showContent = true);
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  void _startTour() {
    HapticFeedback.mediumImpact();
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final tourProvider = Provider.of<TourProvider>(context, listen: false);
    
    // Get real artifacts for this museum from the backend
    final museumArtifacts = appProvider.artifacts
        .where((a) => a.museumId == widget.museumId)
        .toList();

    tourProvider.startTour(widget.museumId, widget.museumName, museumArtifacts);

    Navigator.of(context).pushReplacementNamed('/tour-interactive', arguments: {
      'museumId': widget.museumId,
      'museumName': widget.museumName,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: Stack(
        children: [
          // ─── الخلفية السينمائية ────────────────
          _buildCinematicBackground(),

          // ─── جسيمات متطايرة ───────────────────
          ..._buildParticles(),

          // ─── المحتوى الرئيسي ──────────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // التوهج المركزي
                  _buildCentralGlow(),

                  const SizedBox(height: 48),

                  if (_showContent) ...[
                    // نص الترحيب
                    Text(
                      'مرحباً أيها المستكشف',
                      style: AppTextStyles.displayMedium.copyWith(
                        color: AppColors.goldPrimary,
                      ),
                      textAlign: TextAlign.center,
                    )
                        .animate()
                        .fadeIn(duration: 800.ms)
                        .slideY(begin: 0.3, end: 0),

                    const SizedBox(height: 14),

                    Text(
                      'رحلتك داخل ${widget.museumName} تبدأ الآن',
                      style: AppTextStyles.bodyLarge.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.7,
                      ),
                      textAlign: TextAlign.center,
                    )
                        .animate()
                        .fadeIn(delay: 300.ms, duration: 700.ms)
                        .slideY(begin: 0.2, end: 0),

                    const SizedBox(height: 10),

                    Text(
                      '✨ سافر عبر الزمن واكتشف أسرار الحضارة المصرية العريقة ✨',
                      style: AppTextStyles.captionText.copyWith(
                        color: AppColors.goldLight.withOpacity(0.7),
                        fontSize: 12,
                        height: 1.6,
                      ),
                      textAlign: TextAlign.center,
                    ).animate().fadeIn(delay: 600.ms),

                    const SizedBox(height: 60),

                    // إحصاءات الجولة
                    _buildTourStats()
                        .animate()
                        .fadeIn(delay: 800.ms)
                        .slideY(begin: 0.2, end: 0),

                    const SizedBox(height: 48),

                    // زر البدء
                    GlowButton(
                      text: 'ابدأ الجولة التفاعلية',
                      icon: const Icon(Icons.explore_rounded, color: AppColors.bgPrimary, size: 22),
                      onTap: _startTour,
                      height: 58,
                    )
                        .animate()
                        .fadeIn(delay: 1000.ms)
                        .scale(delay: 1000.ms, curve: Curves.elasticOut),

                    const SizedBox(height: 16),

                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'ليس الآن',
                        style: AppTextStyles.bodySmall.copyWith(color: AppColors.textHint),
                      ),
                    ).animate().fadeIn(delay: 1200.ms),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCinematicBackground() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, _) {
        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 1.2,
              colors: [
                AppColors.goldPrimary.withOpacity(0.08 + _pulseController.value * 0.04),
                AppColors.bgPrimary,
                AppColors.bgSecondary,
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCentralGlow() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, _) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // حلقات متحركة
            Container(
              width: 200 + _pulseController.value * 30,
              height: 200 + _pulseController.value * 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.goldPrimary.withOpacity(0.1 + _pulseController.value * 0.1),
                  width: 1,
                ),
              ),
            ),
            Container(
              width: 150 + _pulseController.value * 20,
              height: 150 + _pulseController.value * 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.goldPrimary.withOpacity(0.15 + _pulseController.value * 0.1),
                  width: 1.5,
                ),
              ),
            ),
            // الأيقونة المركزية
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.goldGradient,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.goldPrimary.withOpacity(0.4 + _pulseController.value * 0.3),
                    blurRadius: 40 + _pulseController.value * 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Center(
                child: Text('🏛️', style: TextStyle(fontSize: 50)),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTourStats() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _statItem('⚡', '0 XP', 'نقاط البداية'),
        _statDivider(),
        _statItem('🎯', '5 مهام', 'في انتظارك'),
        _statDivider(),
        _statItem('🏆', '6 إنجازات', 'يمكن فتحها'),
      ],
    );
  }

  Widget _statItem(String emoji, String value, String label) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 6),
        Text(value, style: AppTextStyles.labelLarge.copyWith(color: AppColors.goldPrimary)),
        Text(label, style: AppTextStyles.captionText),
      ],
    );
  }

  Widget _statDivider() {
    return Container(width: 1, height: 40, color: AppColors.divider);
  }

  List<Widget> _buildParticles() {
    return List.generate(12, (i) {
      final left = (i * 30.0) % MediaQuery.of(context).size.width;
      return Positioned(
        left: left,
        top: -20,
        child: AnimatedBuilder(
          animation: _particleController,
          builder: (context, _) {
            final progress = (_particleController.value + i * 0.08) % 1.0;
            return Opacity(
              opacity: (1 - progress) * 0.6,
              child: Transform.translate(
                offset: Offset(0, progress * MediaQuery.of(context).size.height * 1.2),
                child: Container(
                  width: (i % 3 == 0) ? 4 : 2,
                  height: (i % 3 == 0) ? 4 : 2,
                  decoration: BoxDecoration(
                    color: AppColors.goldPrimary.withOpacity(0.7),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          },
        ),
      );
    });
  }
}
