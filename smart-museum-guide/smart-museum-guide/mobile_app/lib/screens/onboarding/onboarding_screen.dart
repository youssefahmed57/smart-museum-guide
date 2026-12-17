import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/glow_button.dart';

class OnboardingPage {
  final String emoji;
  final String title;
  final String subtitle;
  final String description;
  final Color accentColor;
  final LinearGradient gradient;

  const OnboardingPage({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.accentColor,
    required this.gradient,
  });
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingPage> _pages = const [
    OnboardingPage(
      emoji: '🏛️',
      title: 'اكتشف الحضارات',
      subtitle: 'جولات ذكية تفاعلية',
      description:
          'استكشف أعرق المتاحف المصرية بتجربة سينمائية فريدة تأخذك في رحلة عبر آلاف السنين من التاريخ والحضارة',
      accentColor: Color(0xFFC9A84C),
      gradient: LinearGradient(
        colors: [Color(0xFF080810), Color(0xFF1A1008)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    OnboardingPage(
      emoji: '📡',
      title: 'تفاعل عبر NFC',
      subtitle: 'اقترب واكتشف',
      description:
          'اقترب من القطع الأثرية وسيهتز هاتفك تلقائياً لفتح قصتها الكاملة مع سرد صوتي تاريخي رائع',
      accentColor: Color(0xFF3498DB),
      gradient: LinearGradient(
        colors: [Color(0xFF080810), Color(0xFF080F1A)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    OnboardingPage(
      emoji: '🎫',
      title: 'تذاكر رقمية',
      subtitle: 'احجز وادخل بسهولة',
      description:
          'احجز تذكرتك بخطوات بسيطة واحصل على رمز QR الخاص بك للدخول الفوري للمتحف بدون طوابير',
      accentColor: Color(0xFF2ECC71),
      gradient: LinearGradient(
        colors: [Color(0xFF080810), Color(0xFF081A0E)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    OnboardingPage(
      emoji: '🗺️',
      title: 'خريطة تفاعلية',
      subtitle: 'لا تضيع أبداً',
      description:
          'تابع موقعك داخل المتحف بخريطة ذكية تُرشدك إلى القطع الأثرية والمهام والمناطق المثيرة',
      accentColor: Color(0xFFE74C3C),
      gradient: LinearGradient(
        colors: [Color(0xFF080810), Color(0xFF1A0808)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    OnboardingPage(
      emoji: '🏆',
      title: 'اجمع الإنجازات',
      subtitle: 'استحق لقبك',
      description:
          'اكسب نقاط XP وافتح الشارات والإنجازات مع كل قطعة تكتشفها، وتسلق سلم المستكشفين العرب',
      accentColor: Color(0xFFC9A84C),
      gradient: LinearGradient(
        colors: [Color(0xFF080810), Color(0xFF1A1408)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_onboarding', true);
    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _completeOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final page = _pages[_currentPage];
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        decoration: BoxDecoration(gradient: page.gradient),
        child: SafeArea(
          child: Column(
            children: [
              // ─── تخطي ──────────────────────────
              _buildSkipButton(),

              // ─── صفحات التعريف ─────────────────
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (i) => setState(() => _currentPage = i),
                  itemBuilder: (context, index) =>
                      _buildPage(_pages[index], index),
                ),
              ),

              // ─── مؤشرات الصفحات ─────────────────
              _buildBottomSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSkipButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (_currentPage < _pages.length - 1)
            TextButton(
              onPressed: _completeOnboarding,
              child: Text(
                'تخطي',
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.textHint,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPage(OnboardingPage page, int index) {
    final isActive = _currentPage == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // الإيموجي الرئيسي
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            width: isActive ? 160 : 140,
            height: isActive ? 160 : 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: page.accentColor.withOpacity(0.12),
              border: Border.all(
                color: page.accentColor.withOpacity(isActive ? 0.5 : 0.2),
                width: 2,
              ),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: page.accentColor.withOpacity(0.25),
                        blurRadius: 50,
                        spreadRadius: 10,
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: Text(
                page.emoji,
                style: TextStyle(fontSize: isActive ? 72 : 60),
              ),
            ),
          )
              .animate(key: ValueKey(index))
              .scale(
                duration: 600.ms,
                curve: Curves.elasticOut,
                begin: const Offset(0.7, 0.7),
              )
              .fadeIn(duration: 400.ms),

          const SizedBox(height: 40),

          // التسمية الصغيرة
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: page.accentColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: page.accentColor.withOpacity(0.3),
              ),
            ),
            child: Text(
              page.subtitle,
              style: AppTextStyles.labelSmall.copyWith(
                color: page.accentColor,
                letterSpacing: 1.0,
              ),
            ),
          )
              .animate(key: ValueKey('sub$index'))
              .fadeIn(delay: 200.ms, duration: 400.ms)
              .slideY(begin: 0.3, end: 0),

          const SizedBox(height: 16),

          // العنوان الرئيسي
          Text(
            page.title,
            style: AppTextStyles.displayMedium.copyWith(
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          )
              .animate(key: ValueKey('title$index'))
              .fadeIn(delay: 300.ms, duration: 500.ms)
              .slideY(begin: 0.3, end: 0),

          const SizedBox(height: 18),

          // الوصف
          Text(
            page.description,
            style: AppTextStyles.bodyMedium.copyWith(
              height: 1.8,
            ),
            textAlign: TextAlign.center,
          )
              .animate(key: ValueKey('desc$index'))
              .fadeIn(delay: 400.ms, duration: 500.ms)
              .slideY(begin: 0.2, end: 0),
        ],
      ),
    );
  }

  Widget _buildBottomSection() {
    final isLast = _currentPage == _pages.length - 1;
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 20, 32, 40),
      child: Column(
        children: [
          // مؤشر الصفحات
          SmoothPageIndicator(
            controller: _pageController,
            count: _pages.length,
            effect: ExpandingDotsEffect(
              dotColor: AppColors.divider,
              activeDotColor: _pages[_currentPage].accentColor,
              dotHeight: 6,
              dotWidth: 6,
              expansionFactor: 3,
            ),
          ),

          const SizedBox(height: 32),

          // زر التالي
          GlowButton(
            text: isLast ? 'ابدأ الآن' : 'التالي',
            color: _pages[_currentPage].accentColor,
            textColor: AppColors.bgPrimary,
            onTap: _nextPage,
            icon: isLast
                ? const Icon(Icons.rocket_launch_rounded,
                    color: AppColors.bgPrimary, size: 20)
                : const Icon(Icons.arrow_back_rounded,
                    color: AppColors.bgPrimary, size: 20),
          ),
        ],
      ),
    );
  }
}
