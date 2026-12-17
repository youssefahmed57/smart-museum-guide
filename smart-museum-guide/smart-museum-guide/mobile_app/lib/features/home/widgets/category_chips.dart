import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class CategoryChips extends StatelessWidget {
  const CategoryChips({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = [
      {'label': 'Pharaonic', 'icon': Icons.account_balance},
      {'label': 'Islamic', 'icon': Icons.mosque},
      {'label': 'Roman', 'icon': Icons.account_balance_wallet},
      {'label': 'Coptic', 'icon': Icons.church},
    ];

    return SizedBox(
      height: 50,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final cat = categories[index];
          return Chip(
            backgroundColor: AppColors.surfaceLighter,
            side: BorderSide(color: AppColors.goldPrimary.withOpacity(0.3)),
            labelPadding: const EdgeInsets.symmetric(horizontal: 8),
            avatar: Icon(cat['icon'] as IconData, color: AppColors.goldPrimary, size: 18),
            label: Text(
              cat['label'] as String,
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textPrimary),
            ),
            padding: const EdgeInsets.all(8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ).animate().fadeIn(delay: Duration(milliseconds: 100 * index)).slideX();
        },
      ),
    );
  }
}
