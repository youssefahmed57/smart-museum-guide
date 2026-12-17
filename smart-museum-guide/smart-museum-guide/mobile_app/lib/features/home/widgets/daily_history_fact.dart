import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class DailyHistoryFact extends StatelessWidget {
  const DailyHistoryFact({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceLighter,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.goldGlow, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.history_edu, color: AppColors.goldPrimary),
              const SizedBox(width: 8),
              Text(
                "Fact of the Day",
                style: AppTextStyles.h3.copyWith(color: AppColors.goldPrimary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            "The Great Pyramid of Giza was originally covered in highly polished white limestone casing stones, making it shine brightly in the sun.",
            style: AppTextStyles.bodyMedium.copyWith(height: 1.5),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.1);
  }
}
