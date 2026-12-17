import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/glow_button.dart';
import '../../providers/app_provider.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final museumId = args?['museumId'] as String? ?? '';
    final museumName = args?['museumName'] as String? ?? 'المتحف';

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_outline_rounded,
                    color: AppColors.success,
                    size: 80,
                  ),
                ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
                const SizedBox(height: 32),
                Text(
                  'تم تأكيد الدخول بنجاح!',
                  style: AppTextStyles.headlineLarge.copyWith(color: AppColors.goldPrimary),
                  textAlign: TextAlign.center,
                ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
                const SizedBox(height: 16),
                Text(
                  'مرحباً بك في $museumName.\nنتمنى لك جولة ممتعة وملهمة.',
                  style: AppTextStyles.bodyMedium,
                  textAlign: TextAlign.center,
                ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0),
                const SizedBox(height: 48),
                GlowButton(
                  text: 'ابدأ الجولة الآن',
                  icon: const Icon(Icons.play_arrow_rounded, color: AppColors.bgPrimary),
                  onTap: () {
                    // Update AppProvider to mark tour as active
                    Provider.of<AppProvider>(context, listen: false).setIsTourActive(true);
                    Navigator.of(context).pushReplacementNamed('/tour-started', arguments: {
                      'museumId': museumId,
                      'museumName': museumName,
                    });
                  },
                ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.2, end: 0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
