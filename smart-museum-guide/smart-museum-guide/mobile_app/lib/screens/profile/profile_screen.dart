import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/glow_button.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: Text('حسابي', style: AppTextStyles.headlineLarge),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: AppColors.goldPrimary),
            onPressed: () => Navigator.of(context).pushNamed('/settings'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, _) {
          if (!provider.isLoggedIn) {
            return _buildLoginPrompt(context);
          }
          return _buildProfileContent(context, provider);
        },
      ),
    );
  }

  Widget _buildLoginPrompt(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('👤', style: TextStyle(fontSize: 64))
                .animate()
                .scale(duration: 600.ms, curve: Curves.elasticOut),
            const SizedBox(height: 20),
            Text('سجّل دخولك لإدارة حسابك', style: AppTextStyles.headlineSmall, textAlign: TextAlign.center),
            const SizedBox(height: 30),
            GlowButton(
              text: 'تسجيل الدخول',
              width: 200,
              onTap: () => Navigator.of(context).pushNamed('/login'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileContent(BuildContext context, AppProvider provider) {
    final user = provider.currentUser!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Header Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1A1508), AppColors.bgCard],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.goldPrimary.withOpacity(0.3)),
              boxShadow: [BoxShadow(color: AppColors.goldGlow, blurRadius: 15)],
            ),
            child: Row(
              children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.goldGradient,
                  ),
                  child: const Center(child: Text('👤', style: TextStyle(fontSize: 30))),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name, style: AppTextStyles.headlineMedium),
                      const SizedBox(height: 4),
                      Text(user.email, style: AppTextStyles.captionText),
                      if (user.phoneNumber != null && user.phoneNumber!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(user.phoneNumber!, style: AppTextStyles.captionText),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ).animate().fadeIn().slideY(begin: 0.1, end: 0),

          const SizedBox(height: 30),

          // Menu Items
          _buildMenuSection('إعدادات الحساب', [
            _MenuItem(Icons.edit_outlined, 'تعديل الملف الشخصي', () {}),
            _MenuItem(Icons.lock_outline, 'تغيير كلمة المرور', () {}),
          ]),
          
          _buildMenuSection('نشاطي', [
            _MenuItem(Icons.confirmation_number_outlined, 'تذاكري السابقة', () => Navigator.of(context).pushNamed('/my-tickets')),
            _MenuItem(Icons.emoji_events_outlined, 'إنجازاتي', () => Navigator.of(context).pushNamed('/achievements')),
          ]),

          _buildMenuSection('الدعم والمساعدة', [
            _MenuItem(Icons.help_outline, 'مركز المساعدة', () => Navigator.of(context).pushNamed('/help')),
            _MenuItem(Icons.privacy_tip_outlined, 'سياسة الخصوصية', () => Navigator.of(context).pushNamed('/privacy')),
          ]),

          const SizedBox(height: 20),

          // Logout Button
          GestureDetector(
            onTap: () {
              provider.logout();
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.error.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.logout_rounded, color: AppColors.error, size: 20),
                  const SizedBox(width: 8),
                  Text('تسجيل الخروج', style: AppTextStyles.labelLarge.copyWith(color: AppColors.error)),
                ],
              ),
            ),
          ).animate().fadeIn(delay: 400.ms),
          
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildMenuSection(String title, List<_MenuItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12, right: 8),
          child: Text(title, style: AppTextStyles.labelMedium.copyWith(color: AppColors.textHint)),
        ),
        Container(
          margin: const EdgeInsets.only(bottom: 24),
          decoration: BoxDecoration(
            color: AppColors.bgSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            children: items.asMap().entries.map((e) {
              final isLast = e.key == items.length - 1;
              return Column(
                children: [
                  ListTile(
                    onTap: e.value.onTap,
                    leading: Icon(e.value.icon, color: AppColors.goldPrimary, size: 22),
                    title: Text(e.value.title, style: AppTextStyles.bodyLarge),
                    trailing: const Icon(Icons.arrow_forward_ios, color: AppColors.iconDefault, size: 14),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  ),
                  if (!isLast)
                    const Divider(color: AppColors.divider, height: 1, indent: 50),
                ],
              );
            }).toList(),
          ),
        ).animate().fadeIn(delay: 200.ms),
      ],
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  _MenuItem(this.icon, this.title, this.onTap);
}
