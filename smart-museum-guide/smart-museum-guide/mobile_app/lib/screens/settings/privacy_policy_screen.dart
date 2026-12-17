import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: Text('سياسة الخصوصية', style: AppTextStyles.headlineMedium),
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_ios),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('تاريخ آخر تحديث: ١ يونيو ٢٠٢٦', style: AppTextStyles.captionText),
            const SizedBox(height: 24),
            
            _buildSection('١. جمع البيانات', 'نحن نجمع فقط البيانات الأساسية اللازمة لإنشاء حسابك وتسهيل حجز التذاكر، مثل الاسم والبريد الإلكتروني ورقم الهاتف.'),
            _buildSection('٢. استخدام البيانات', 'تُستخدم بياناتك لإرسال التذاكر الرقمية (QR Code) ولتحسين تجربتك داخل التطبيق وتوفير إشعارات متعلقة بالجولات.'),
            _buildSection('٣. تقنية NFC والموقع', 'يطلب التطبيق استخدام تقنية NFC والموقع الجغرافي فقط أثناء تفعيل "الجولة التفاعلية" داخل المتحف لتقديم تجربة غامرة، ولا يتم تتبع موقعك خارج إطار المتحف.'),
            _buildSection('٤. الأمان', 'نحن نستخدم بروتوكولات تشفير متقدمة لحماية بياناتك الشخصية من أي وصول غير مصرح به.'),
            _buildSection('٥. التعديلات', 'نحتفظ بالحق في تعديل سياسة الخصوصية هذه في أي وقت. سيتم إشعارك بأي تغييرات جوهرية تطرأ عليها.'),
            
            const SizedBox(height: 40),
            Center(
              child: Text(
                'حقوق النشر محفوظة © ٢٠٢٦ المتحف الذكي',
                style: AppTextStyles.captionText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.labelLarge.copyWith(color: AppColors.goldPrimary)),
          const SizedBox(height: 8),
          Text(content, style: AppTextStyles.bodyMedium.copyWith(height: 1.8, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
