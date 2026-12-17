
import 'package:flutter/material.dart';
import '../models.dart';
import '../mock_data.dart' as mock;
import '../services/gemini_service.dart';

class AppProvider with ChangeNotifier {
  // Global State
  Language _language = Language.ar;
  ThemeMode _themeMode = ThemeMode.dark;
  User? _currentUser;
  
  // Services
  final GeminiService _geminiService = GeminiService();

  // Getters
  Language get language => _language;
  ThemeMode get themeMode => _themeMode;
  User? get currentUser => _currentUser;
  GeminiService get geminiService => _geminiService;

  bool get isLoggedIn => _currentUser != null;

  // Localization Helper
  String t(String key) {
    return mock.translations[key]?.get(_language) ?? key;
  }
  
  String getLocalized(LocalizedString ls) {
    return ls.get(_language);
  }

  // Setters & Actions
  void setLanguage(Language lang) {
    _language = lang;
    notifyListeners();
  }

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  // Auth (Mock)
  Future<bool> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1)); // Mock Network
    if (email.toLowerCase() == mock.mockUser.email.toLowerCase() && password == mock.mockUser.password) {
      _currentUser = mock.mockUser;
      _updateLevel(); // initial check
      notifyListeners();
      return true;
    }
    return false;
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  void register(String name, String email, String password) {
      // Mock registration
      _currentUser = mock.mockUser.copyWith(name: name, points: 0, level: 'Novice'); 
      notifyListeners();
  }

  // Logic
  void toggleFavorite(String artifactId) {
    if (_currentUser == null) return;
    
    final favs = List<String>.from(_currentUser!.favorites);
    if (favs.contains(artifactId)) {
      favs.remove(artifactId);
    } else {
      favs.add(artifactId);
    }
    
    _currentUser = _currentUser!.copyWith(favorites: favs);
    notifyListeners();
  }

  bool isFavorite(String artifactId) {
    if (_currentUser == null) return false;
    return _currentUser!.favorites.contains(artifactId);
  }

  // GAMIFICATION
  void addPoints(int amount) {
      if (_currentUser == null) return;
      final newPoints = _currentUser!.points + amount;
      _currentUser = _currentUser!.copyWith(points: newPoints);
      _updateLevel();
      notifyListeners();
  }

  void _updateLevel() {
      if (_currentUser == null) return;
      String newLevel = _currentUser!.level;
      final p = _currentUser!.points;

      if (p < 100) {
          newLevel = _language == Language.ar ? 'مبتدئ' : 'Novice';
      } else if (p < 500) {
          newLevel = _language == Language.ar ? 'مستكشف' : 'Explorer';
      } else {
          newLevel = _language == Language.ar ? 'عالم مصريات' : 'Egyptologist';
      }
      
      // Update if changed
      _currentUser = _currentUser!.copyWith(level: newLevel);
      // We don't notify here because addPoints will notify, but if called internally safe to leave
  }
}
