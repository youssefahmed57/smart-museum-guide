import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/app_provider.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // انتظر التهيئة
    await Future.delayed(const Duration(milliseconds: 2800));
    if (!mounted) return;

    final provider = Provider.of<AppProvider>(context, listen: false);
    await provider.initialize();

    if (!mounted) return;

    final prefs = await SharedPreferences.getInstance();
    final hasSeenOnboarding = prefs.getBool('has_seen_onboarding') ?? false;

    if (!hasSeenOnboarding) {
      Navigator.of(context).pushReplacementNamed('/onboarding');
    } else if (provider.isLoggedIn) {
      Navigator.of(context).pushReplacementNamed('/home');
    } else {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.splashGradient,
        ),
        child: Stack(
          children: [
            // ─── خلفية نجوم متحركة ─────────────
            ..._buildStarField(),

            // ─── المحتوى المركزي ───────────────
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // توهج خلفي
                  _buildGlowOrb(),

                  const SizedBox(height: 32),

                  // شعار الأيقونة
                  _buildLogo(),

                  const SizedBox(height: 28),

                  // الاسم العربي
                  Text(
                    'المتحف الذكي',
                    style: AppTextStyles.splashTitle,
                  )
                      .animate()
                      .fadeIn(delay: 800.ms, duration: 800.ms)
                      .slideY(begin: 0.3, end: 0),

                  const SizedBox(height: 10),

                  Text(
                    'رحلتك عبر الحضارات',
                    style: AppTextStyles.goldSubtitle,
                  )
                      .animate()
                      .fadeIn(delay: 1200.ms, duration: 600.ms)
                      .slideY(begin: 0.3, end: 0),

                  const SizedBox(height: 60),

                  // مؤشر التحميل
                  _buildLoadingIndicator(),
                ],
              ),
            ),

            // ─── نص الإصدار أسفل الشاشة ────────
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Text(
                'الإصدار ٢.٠',
                textAlign: TextAlign.center,
                style: AppTextStyles.captionText,
              ).animate().fadeIn(delay: 1500.ms),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlowOrb() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, _) {
        return Container(
          width: 180,
          height: 180,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.goldPrimary.withOpacity(
                  0.1 + _pulseController.value * 0.15,
                ),
                blurRadius: 60 + _pulseController.value * 40,
                spreadRadius: 10 + _pulseController.value * 20,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLogo() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // حلقات التوهج
        AnimatedBuilder(
          animation: _pulseController,
          builder: (context, _) => Container(
            width: 130 + _pulseController.value * 10,
            height: 130 + _pulseController.value * 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.goldPrimary.withOpacity(
                  0.1 + _pulseController.value * 0.1,
                ),
                width: 1,
              ),
            ),
          ),
        ),
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.goldGradient,
            boxShadow: [
              BoxShadow(
                color: AppColors.goldGlow,
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: const Center(
            child: Text(
              '🏛️',
              style: TextStyle(fontSize: 44),
            ),
          ),
        ).animate().scale(
              delay: 300.ms,
              duration: 800.ms,
              curve: Curves.elasticOut,
            ),
      ],
    );
  }

  Widget _buildLoadingIndicator() {
    return Column(
      children: [
        SizedBox(
          width: 120,
          child: LinearProgressIndicator(
            backgroundColor: AppColors.divider,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.goldPrimary),
            minHeight: 2,
          ),
        ).animate().fadeIn(delay: 1800.ms),
        const SizedBox(height: 12),
        Text(
          'جارٍ التحميل...',
          style: AppTextStyles.captionText,
        ).animate().fadeIn(delay: 2000.ms),
      ],
    );
  }

  List<Widget> _buildStarField() {
    final stars = <Widget>[];
    final positions = [
      [0.1, 0.1], [0.8, 0.05], [0.3, 0.2], [0.7, 0.15],
      [0.15, 0.4], [0.9, 0.3], [0.05, 0.6], [0.85, 0.55],
      [0.2, 0.75], [0.75, 0.7], [0.4, 0.85], [0.6, 0.9],
      [0.5, 0.08], [0.25, 0.55], [0.65, 0.45],
    ];
    for (int i = 0; i < positions.length; i++) {
      final pos = positions[i];
      stars.add(
        Positioned(
          left: MediaQuery.of(context).size.width * pos[0],
          top: MediaQuery.of(context).size.height * pos[1],
          child: Container(
            width: (i % 3 == 0) ? 3 : 2,
            height: (i % 3 == 0) ? 3 : 2,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.goldPrimary.withOpacity(0.3 + (i % 4) * 0.1),
            ),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .fadeIn(delay: Duration(milliseconds: i * 200))
              .then()
              .fadeOut(duration: 1500.ms),
        ),
      );
    }
    return stars;
  }
}
