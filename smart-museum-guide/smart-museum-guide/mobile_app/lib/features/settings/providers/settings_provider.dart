import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../models.dart';

class SettingsProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;
  Language _language = Language.ar;

  ThemeMode get themeMode => _themeMode;
  Language get language => _language;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLang = prefs.getString('language') ?? 'ar';
    _language = savedLang == 'en' ? Language.en : Language.ar;
    
    final savedTheme = prefs.getString('theme') ?? 'dark';
    _themeMode = savedTheme == 'light' ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  void toggleTheme() async {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme', _themeMode == ThemeMode.dark ? 'dark' : 'light');
    notifyListeners();
  }

  void setLanguage(Language lang) async {
    _language = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', lang == Language.ar ? 'ar' : 'en');
    notifyListeners();
  }

  String t(String key) {
    final translations = {
      'ar': {
        'welcome': 'مرحباً بك',
        'login': 'تسجيل الدخول',
        'register': 'تسجيل جديد',
        'email': 'البريد الإلكتروني',
        'password': 'كلمة المرور',
        'museums': 'المتاحف',
        'home': 'الرئيسية',
        'profile': 'الحساب',
        'scanner': 'الماسح',
        'plan': 'مخطط الرحلة',
      },
      'en': {
        'welcome': 'Welcome',
        'login': 'Login',
        'register': 'Register',
        'email': 'Email',
        'password': 'Password',
        'museums': 'Museums',
        'home': 'Home',
        'profile': 'Profile',
        'scanner': 'Scanner',
        'plan': 'Plan Tour',
      }
    };
    final langKey = _language == Language.ar ? 'ar' : 'en';
    return translations[langKey]?[key] ?? key;
  }
}
