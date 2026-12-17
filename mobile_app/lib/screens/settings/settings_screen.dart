
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../models.dart' as app_models;
import 'privacy_policy_screen.dart';
import 'help_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Mock states
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);

    // Init values if needed (mock)
    if (_nameController.text.isEmpty && appProvider.currentUser != null) {
        _nameController.text = appProvider.currentUser!.name;
        _phoneController.text = appProvider.currentUser!.phoneNumber ?? '';
    }

    return Scaffold(
        appBar: AppBar(
            title: Text(appProvider.t('settings')),
            backgroundColor: Colors.transparent,
            elevation: 0,
        ),
        body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
                // Language
                _buildSectionHeader(context, appProvider.t('selectLanguage'), Icons.language),
                Row(
                    children: [
                        Expanded(child: _buildLangButton(context, appProvider, app_models.Language.ar, "العربية")),
                        const SizedBox(width: 16),
                        Expanded(child: _buildLangButton(context, appProvider, app_models.Language.en, "English")),
                    ],
                ),
                // Appearance
                _buildSectionHeader(context, appProvider.t('appearance') == 'Appearance' ? 'Appearance' : 'المظهر', Icons.brightness_6),
                SwitchListTile(
                    title: Text(appProvider.themeMode == ThemeMode.dark ? (appProvider.language == app_models.Language.ar ? "الوضع الليلي" : "Dark Mode") : (appProvider.language == app_models.Language.ar ? "الوضع النهاري" : "Light Mode"), style: const TextStyle(color: Colors.white)),
                    value: appProvider.themeMode == ThemeMode.dark,
                    onChanged: (val) => appProvider.toggleTheme(),
                    secondary: Icon(appProvider.themeMode == ThemeMode.dark ? Icons.dark_mode : Icons.light_mode, color: Theme.of(context).primaryColor),
                    tileColor: Colors.white10,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                const SizedBox(height: 32),

                // Personal Info
                _buildSectionHeader(context, appProvider.t('personalInfo'), Icons.person),
                TextField(
                    controller: _nameController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                        labelText: appProvider.t('name'),
                        filled: true, fillColor: Colors.white10,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                ),
                const SizedBox(height: 16),
                TextField(
                    controller: _phoneController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                        labelText: appProvider.t('phone'),
                         filled: true, fillColor: Colors.white10,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                    onPressed: () {
                         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(appProvider.t('saveChanges'))));
                    },
                    icon: const Icon(Icons.save),
                    label: Text(appProvider.t('saveChanges')),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white10,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50)
                    ),
                ),

                const SizedBox(height: 32),
                // Security
                _buildSectionHeader(context, appProvider.t('accountSecurity'), Icons.security),
                ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.lock),
                    label: Text(appProvider.t('changePassword')),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white10,
                        foregroundColor: Colors.white,
                         minimumSize: const Size(double.infinity, 50)
                    ),
                ),
                
                const SizedBox(height: 32),
                // Support
                _buildSectionHeader(context, appProvider.t('support') == 'Support' ? 'Support' : 'الدعم والمساعدة', Icons.help),
                ListTile(
                    leading: Icon(Icons.privacy_tip, color: Theme.of(context).primaryColor),
                    title: const Text("Privacy Policy", style: TextStyle(color: Colors.white)),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                    onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()));
                    },
                    tileColor: Colors.white10,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                const SizedBox(height: 12),
                ListTile(
                    leading: Icon(Icons.question_answer, color: Theme.of(context).primaryColor),
                    title: const Text("Help & FAQ", style: TextStyle(color: Colors.white)),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                    onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpScreen()));
                    },
                    tileColor: Colors.white10,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                
                const SizedBox(height: 48),
                const Center(child: Text("Version 1.0.2 • Built with Gemini AI", style: TextStyle(color: Colors.grey))),
            ],
        )
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, IconData icon) {
      return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
              children: [
                  Icon(icon, color: Theme.of(context).primaryColor, size: 20),
                  const SizedBox(width: 8),
                  Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ],
          ),
      );
  }

  Widget _buildLangButton(BuildContext context, AppProvider provider, app_models.Language lang, String label) {
      final isSelected = provider.language == lang;
      return GestureDetector(
          onTap: () => provider.setLanguage(lang),
          child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: isSelected ? Theme.of(context).primaryColor : Colors.transparent,
                  border: Border.all(color: isSelected ? Theme.of(context).primaryColor : Colors.grey),
                  borderRadius: BorderRadius.circular(12)
              ),
              child: Text(label, style: TextStyle(
                  color: isSelected ? Colors.black : Colors.grey,
                  fontWeight: FontWeight.bold
              )),
          ),
      );
  }
}
