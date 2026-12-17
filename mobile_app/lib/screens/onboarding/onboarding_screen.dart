
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../models.dart';
import '../auth/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

    OnboardingItem(
        titleEn: "Explore Ancient History", 
        titleAr: "استكشف التاريخ القديم",
        descEn: "Scan artifacts and uncover their secrets with AI.",
        descAr: "امسح القطع الأثرية واكتشف أسرارها باستخدام الذكاء الاصطناعي.",
        icon: Icons.search,
        image: "assets/images/onboarding_scan.png"
    ),
    OnboardingItem(
        titleEn: "Plan Your Visit", 
        titleAr: "خطط زيارتك",
        descEn: "Create smart itineraries tailored to your availability.",
        descAr: "أنشئ خطة زيارة ذكية تناسب وقتك واهتماماتك.",
        icon: Icons.calendar_today,
        image: "assets/images/onboarding_plan.png"
    ),
    OnboardingItem(
        titleEn: "Unlock Rewards", 
        titleAr: "احصل على مكافآت",
        descEn: "Take quizzes, earn points, and level up your profile.",
        descAr: "حل الاختبارات، واجمع النقاط، وارفع مستواك.",
        icon: Icons.emoji_events,
        image: "assets/images/onboarding_rewards.png"
    ),

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final isAr = appProvider.language == Language.ar;

    return Scaffold(
        body: Stack(
            children: [
                // Background
                PageView.builder(
                    controller: _pageController,
                    onPageChanged: (idx) => setState(() => _currentPage = idx),
                    itemCount: _items.length,
                    itemBuilder: (context, index) {
                         return Image.asset(
                             _items[index].image, 
                             fit: BoxFit.cover,
                             color: Colors.black.withOpacity(0.6),
                             colorBlendMode: BlendMode.darken,
                         );
                    },
                ),
                
                // Content
                SafeArea(
                    child: Column(
                        children: [
                            Align(
                                alignment: Alignment.topRight,
                                child: TextButton(
                                    onPressed: () => _finishOnboarding(context),
                                    child: Text(
                                        isAr ? "تخطي" : "Skip", 
                                        style: const TextStyle(color: Colors.white, fontSize: 16)
                                    )
                                )
                            ),
                            const Spacer(),
                            Container(
                                padding: const EdgeInsets.all(24),
                                decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                        begin: Alignment.bottomCenter,
                                        end: Alignment.topCenter,
                                        colors: [Colors.black, Colors.transparent]
                                    )
                                ),
                                child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                        Icon(_items[_currentPage].icon, size: 60, color: const Color(0xFFD4AF37)),
                                        const SizedBox(height: 24),
                                        Text(
                                            isAr ? _items[_currentPage].titleAr : _items[_currentPage].titleEn,
                                            style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                                            textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                            isAr ? _items[_currentPage].descAr : _items[_currentPage].descEn,
                                            style: const TextStyle(color: Colors.white70, fontSize: 16),
                                            textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: 48),
                                        
                                        // Dots
                                        Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: List.generate(_items.length, (index) {
                                                return AnimatedContainer(
                                                    duration: const Duration(milliseconds: 300),
                                                    margin: const EdgeInsets.symmetric(horizontal: 4),
                                                    height: 8,
                                                    width: _currentPage == index ? 24 : 8,
                                                    decoration: BoxDecoration(
                                                        color: _currentPage == index ? const Color(0xFFD4AF37) : Colors.white24,
                                                        borderRadius: BorderRadius.circular(4)
                                                    ),
                                                );
                                            }),
                                        ),
                                        const SizedBox(height: 24),

                                        ElevatedButton(
                                            onPressed: () {
                                                if (_currentPage == _items.length - 1) {
                                                    _finishOnboarding(context);
                                                } else {
                                                    _pageController.nextPage(
                                                        duration: const Duration(milliseconds: 500), 
                                                        curve: Curves.ease
                                                    );
                                                }
                                            },
                                            style: ElevatedButton.styleFrom(
                                                backgroundColor: const Color(0xFFD4AF37),
                                                foregroundColor: Colors.black,
                                                padding: const EdgeInsets.all(16),
                                                textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
                                            ),
                                            child: Text(
                                                _currentPage == _items.length - 1 
                                                ? (isAr ? "ابدأ الرحلة" : "Get Started")
                                                : (isAr ? "التالي" : "Next")
                                            ),
                                        )
                                    ],
                                ),
                            )
                        ],
                    ),
                )
            ],
        ),
    );
  }

  void _finishOnboarding(BuildContext context) {
      Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreen())
      );
  }
}

class OnboardingItem {
    final String titleEn, titleAr, descEn, descAr, image;
    final IconData icon;

    OnboardingItem({
        required this.titleEn, required this.titleAr, 
        required this.descEn, required this.descAr, 
        required this.image, required this.icon
    });
}
