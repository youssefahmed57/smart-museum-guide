import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../../models.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../tours/providers/tour_provider.dart';
import '../../../screens/tour/tour_interactive_screen.dart';

class TourStartedScreen extends StatefulWidget {
  final Museum museum;
  const TourStartedScreen({super.key, required this.museum});

  @override
  State<TourStartedScreen> createState() => _TourStartedScreenState();
}

class _TourStartedScreenState extends State<TourStartedScreen> {
  @override
  void initState() {
    super.initState();
    HapticFeedback.heavyImpact();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Cinematic Dark Background with Gold Glow Particles (Simulated with RadialGradient)
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.5,
                  colors: [
                    Color(0xFF2A2000), // Dark gold glow
                    Colors.black,
                  ],
                ),
              ),
            ),
          ),
          
          // Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  // Icon
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black,
                      border: Border.all(color: AppColors.goldPrimary, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.goldGlow,
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.explore, size: 60, color: AppColors.goldPrimary),
                  ).animate().scale(duration: 1.seconds, curve: Curves.easeOutBack).then().shimmer(duration: 2.seconds, color: Colors.white),
                  
                  const SizedBox(height: 40),
                  
                  // Text
                  Text(
                    "Welcome to",
                    style: AppTextStyles.h3.copyWith(color: AppColors.textTertiary, letterSpacing: 4),
                  ).animate().fadeIn(delay: 500.ms, duration: 800.ms).slideY(begin: 0.5),
                  
                  const SizedBox(height: 16),
                  
                  Text(
                    widget.museum.name.en, // Assuming English for cinematic feel, or use provider
                    style: AppTextStyles.h1.copyWith(color: AppColors.goldPrimary, fontSize: 32),
                    textAlign: TextAlign.center,
                  ).animate().fadeIn(delay: 800.ms, duration: 800.ms).slideY(begin: 0.5),
                  
                  const SizedBox(height: 24),
                  
                  Text(
                    "Your interactive journey through history is about to begin. Scan artifacts to uncover their stories and earn rewards.",
                    style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textSecondary, height: 1.5),
                    textAlign: TextAlign.center,
                  ).animate().fadeIn(delay: 1100.ms, duration: 800.ms).slideY(begin: 0.5),
                  
                  const Spacer(),
                  
                  // CTA
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        HapticFeedback.mediumImpact();
                        context.read<TourProvider>().startTour();
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (_) => TourInteractiveScreen(museum: widget.museum))
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        backgroundColor: AppColors.goldPrimary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        elevation: 20,
                        shadowColor: AppColors.goldGlow,
                      ),
                      child: Text(
                        "Start Interactive Tour",
                        style: AppTextStyles.buttonText.copyWith(color: Colors.black, fontSize: 18),
                      ),
                    ),
                  ).animate().fadeIn(delay: 1500.ms, duration: 800.ms).slideY(begin: 1.0),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
