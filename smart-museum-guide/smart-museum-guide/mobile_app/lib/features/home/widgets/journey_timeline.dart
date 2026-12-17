import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/glass_card.dart';

class JourneyTimeline extends StatelessWidget {
  const JourneyTimeline({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "كيف تبدأ جولتك؟",
          style: AppTextStyles.h3,
        ).animate().fadeIn(duration: 500.ms).slideX(begin: 0.1),
        const SizedBox(height: 24),
        GlassCard(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStep(Icons.museum, "1", "اختر متحف", true),
              _buildDivider(),
              _buildStep(Icons.confirmation_num, "2", "احجز تذكرة", false),
              _buildDivider(),
              _buildStep(Icons.qr_code, "3", "امسح QR", false),
              _buildDivider(),
              _buildStep(Icons.play_circle_fill, "4", "ابدأ الجولة", false),
            ],
          ),
        ).animate().fadeIn(duration: 800.ms, delay: 200.ms),
      ],
    );
  }

  Widget _buildStep(IconData icon, String number, String label, bool isActive) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive ? AppColors.goldPrimary : AppColors.surfaceLighter,
                border: Border.all(
                  color: isActive ? AppColors.goldPrimary : Colors.white24,
                  width: 2,
                ),
                boxShadow: isActive ? [
                  BoxShadow(
                    color: AppColors.goldPrimary.withOpacity(0.4),
                    blurRadius: 10,
                    spreadRadius: 2,
                  )
                ] : null,
              ),
              child: Icon(icon, color: isActive ? Colors.black : Colors.grey, size: 20),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.black,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  number,
                  style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.grey,
            fontSize: 10,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        )
      ],
    );
  }

  Widget _buildDivider() {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 24),
        alignment: Alignment.topCenter,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
        ),
      ),
    );
  }
}
