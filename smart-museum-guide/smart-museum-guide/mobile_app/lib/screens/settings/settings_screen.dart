import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _soundEnabled = true;
  bool _hapticEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: Text('الإعدادات', style: AppTextStyles.headlineMedium),
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_ios),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildSectionTitle('التفضيلات العامة'),
          _buildSwitchTile(
            'الإشعارات',
            'تلقي تنبيهات بالحجوزات الجديدة والتحديثات',
            Icons.notifications_active_outlined,
            _notificationsEnabled,
            (val) => setState(() => _notificationsEnabled = val),
          ),
          _buildSwitchTile(
            'المؤثرات الصوتية',
            'تشغيل أصوات داخل الجولة التفاعلية',
            Icons.volume_up_outlined,
            _soundEnabled,
            (val) => setState(() => _soundEnabled = val),
          ),
          _buildSwitchTile(
            'الاهتزاز (Haptic Feedback)',
            'اهتزاز الهاتف عند التفاعل مع NFC',
            Icons.vibration,
            _hapticEnabled,
            (val) => setState(() => _hapticEnabled = val),
          ),
          
          const SizedBox(height: 24),
          _buildSectionTitle('اللغة والتوطين'),
          ListTile(
            leading: const Icon(Icons.language, color: AppColors.goldPrimary),
            title: Text('لغة التطبيق', style: AppTextStyles.bodyLarge),
            subtitle: Text('العربية', style: AppTextStyles.captionText),
            trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textHint),
            tileColor: AppColors.bgSurface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            onTap: () {},
          ),

          const SizedBox(height: 24),
          _buildSectionTitle('حول التطبيق'),
          ListTile(
            leading: const Icon(Icons.info_outline, color: AppColors.goldPrimary),
            title: Text('إصدار التطبيق', style: AppTextStyles.bodyLarge),
            trailing: Text('٢.٠.٠', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textHint)),
            tileColor: AppColors.bgSurface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, right: 8),
      child: Text(title, style: AppTextStyles.labelMedium.copyWith(color: AppColors.textHint)),
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, IconData icon, bool value, ValueChanged<bool> onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: SwitchListTile(
        title: Text(title, style: AppTextStyles.bodyLarge),
        subtitle: Text(subtitle, style: AppTextStyles.captionText),
        secondary: Icon(icon, color: AppColors.goldPrimary),
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.goldPrimary,
        activeTrackColor: AppColors.goldPrimary.withOpacity(0.3),
        inactiveThumbColor: AppColors.textHint,
        inactiveTrackColor: AppColors.bgCard,
      ),
    );
  }
}
