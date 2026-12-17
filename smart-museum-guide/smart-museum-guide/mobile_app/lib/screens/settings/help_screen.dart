import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final faqs = [
      {'q': 'كيف أقوم بحجز تذكرة؟', 'a': 'يمكنك حجز تذكرة من خلال الذهاب إلى قائمة المتاحف، اختيار المتحف المفضل، ثم الضغط على "احجز تذكرة الآن" واتباع الخطوات لاختيار التاريخ والوقت.'},
      {'q': 'كيف أستخدم ماسح NFC؟', 'a': 'عند بدء جولة تفاعلية داخل المتحف، قم بتقريب هاتفك من العلامات المضيئة (NFC Tags) الموجودة بجوار القطع الأثرية لعرض معلوماتها.'},
      {'q': 'أين أجد تذاكري المحجوزة؟', 'a': 'تتوفر جميع تذاكرك (النشطة والسابقة) في علامة التبويب "التذاكر" أسفل الشاشة الرئيسية.'},
      {'q': 'هل يمكنني إلغاء الحجز؟', 'a': 'حالياً، الإلغاء يتم فقط من خلال التواصل مع خدمة العملاء قبل موعد الزيارة بـ ٢٤ ساعة.'},
    ];

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: Text('مركز المساعدة', style: AppTextStyles.headlineMedium),
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_ios),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.goldGradient,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.support_agent_rounded, color: AppColors.bgPrimary, size: 40),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('نحن هنا لمساعدتك!', style: AppTextStyles.headlineSmall.copyWith(color: AppColors.bgPrimary)),
                      Text('تواصل معنا لأي استفسار', style: AppTextStyles.bodySmall.copyWith(color: AppColors.bgPrimary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 30),
          Text('الأسئلة الشائعة', style: AppTextStyles.sectionTitle),
          const SizedBox(height: 16),
          
          ...faqs.map((faq) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: AppColors.bgSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.divider),
              ),
              child: Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  iconColor: AppColors.goldPrimary,
                  collapsedIconColor: AppColors.textHint,
                  title: Text(faq['q']!, style: AppTextStyles.labelMedium),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    Text(faq['a']!, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary, height: 1.6)),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
