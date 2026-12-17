import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/glass_card.dart';

class QuickActionsGrid extends StatelessWidget {
  const QuickActionsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "الخدمات السريعة",
          style: AppTextStyles.h3,
        ).animate().fadeIn(duration: 500.ms).slideX(begin: 0.1),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1.4, // Increased size slightly to make cards bigger and more interactive
          children: [
            _buildActionCard(context, Icons.museum, "استكشف المتاحف", 0),
            _buildActionCard(context, Icons.confirmation_number, "تذاكري", 1),
            _buildActionCard(context, Icons.smart_toy, "المرشد الذكي", 2),
            _buildActionCard(context, Icons.qr_code_scanner, "مسح QR", 3),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard(BuildContext context, IconData icon, String title, int index) {
    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(20),
      child: GlassCard(
        blur: 15,
        opacity: 0.2,
        borderRadius: BorderRadius.circular(20),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: AppColors.goldPrimary),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: 200 + (index * 100))).scale(begin: const Offset(0.9, 0.9));
  }
}
