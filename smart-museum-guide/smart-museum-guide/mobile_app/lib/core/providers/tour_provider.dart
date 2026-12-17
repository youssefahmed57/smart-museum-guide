import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models.dart';

// ═══════════════════════════════════════
// Achievement Model
// ═══════════════════════════════════════
class Achievement {
  final String id;
  final String title;
  final String description;
  final String icon;
  final int xpReward;
  bool isUnlocked;
  DateTime? unlockedAt;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.xpReward,
    this.isUnlocked = false,
    this.unlockedAt,
  });
}

// ═══════════════════════════════════════
// Mission Model
// ═══════════════════════════════════════
class Mission {
  final String id;
  final String title;
  final String description;
  final String icon;
  final int xpReward;
  bool isCompleted;
  final String? targetArtifactId;

  Mission({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.xpReward,
    this.isCompleted = false,
    this.targetArtifactId,
  });
}

// ═══════════════════════════════════════
// Tour Provider — XP + Missions + Achievements
// ═══════════════════════════════════════
class TourProvider extends ChangeNotifier {
  // XP System
  int _totalXp = 0;
  int _sessionXp = 0;
  int _level = 1;

  // Tour State
  bool _isTourActive = false;
  String? _activeMuseumId;
  String? _activeMuseumName;
  DateTime? _tourStartTime;
  int _discoveredArtifacts = 0;
  int _completedMissions = 0;
  final Set<String> _visitedArtifacts = {};
  final List<String> _recentAchievements = [];

  // Missions
  List<Mission> _missions = [];
  late List<Achievement> _achievements;

  TourProvider() {
    _initAchievements();
    _loadFromPrefs();
  }

  // ─── Getters ───────────────────────────
  int get totalXp => _totalXp;
  int get sessionXp => _sessionXp;
  int get level => _level;
  bool get isTourActive => _isTourActive;
  String? get activeMuseumId => _activeMuseumId;
  String? get activeMuseumName => _activeMuseumName;
  DateTime? get tourStartTime => _tourStartTime;
  int get discoveredArtifacts => _discoveredArtifacts;
  int get completedMissions => _completedMissions;
  Set<String> get visitedArtifacts => _visitedArtifacts;
  List<String> get recentAchievements => _recentAchievements;
  List<Mission> get missions => _missions;
  List<Achievement> get achievements => _achievements;
  List<Achievement> get unlockedAchievements => _achievements.where((a) => a.isUnlocked).toList();

  String get levelTitle {
    if (_level >= 10) return 'عالم آثار أسطوري';
    if (_level >= 7) return 'مستكشف محترف';
    if (_level >= 5) return 'صياد الآثار';
    if (_level >= 3) return 'مستكشف متوسط';
    return 'مستكشف مبتدئ';
  }

  int get xpForNextLevel => (_level * 500);
  double get levelProgress => (_totalXp % 500) / 500.0;

  Duration get tourDuration {
    if (_tourStartTime == null) return Duration.zero;
    return DateTime.now().difference(_tourStartTime!);
  }

  // ─── Init ──────────────────────────────
  void _initMissions(List<Artifact> artifacts) {
    _missions.clear();
    
    // Generate a basic scanning mission
    _missions.add(Mission(
      id: 'm_scan_all',
      title: 'مسح القطع الأثرية',
      description: 'استخدم ماسح NFC للتعرف على جميع القطع المتاحة في المتحف',
      icon: '📡',
      xpReward: 250,
      targetArtifactId: null,
    ));

    // Generate up to 4 dynamic missions based on real artifacts
    int limit = artifacts.length > 4 ? 4 : artifacts.length;
    for (int i = 0; i < limit; i++) {
      final artifact = artifacts[i];
      _missions.add(Mission(
        id: 'm_${artifact.id}',
        title: 'اكتشف ${artifact.name.ar}',
        description: 'ابحث عن هذه القطعة في ${artifact.locationInMuseum}',
        icon: '🔍',
        xpReward: 150,
        targetArtifactId: artifact.id,
      ));
    }
  }

  void _initAchievements() {
    _achievements = [
      Achievement(
        id: 'a1',
        title: 'المستكشف الأول',
        description: 'اكتشف أول قطعة أثرية',
        icon: '🥇',
        xpReward: 100,
      ),
      Achievement(
        id: 'a2',
        title: 'صياد الآثار',
        description: 'اكتشف 5 قطع أثرية في جولة واحدة',
        icon: '🏆',
        xpReward: 300,
      ),
      Achievement(
        id: 'a3',
        title: 'عاشق الحضارة',
        description: 'أكمل 3 جولات في متاحف مختلفة',
        icon: '🌟',
        xpReward: 500,
      ),
      Achievement(
        id: 'a4',
        title: 'مكتمل المهام',
        description: 'أكمل جميع المهام في الجولة',
        icon: '✅',
        xpReward: 400,
      ),
      Achievement(
        id: 'a5',
        title: 'ماسح محترف',
        description: 'استخدم NFC 10 مرات',
        icon: '📡',
        xpReward: 200,
      ),
      Achievement(
        id: 'a6',
        title: 'عالم آثار',
        description: 'وصل إلى المستوى 5',
        icon: '🎓',
        xpReward: 600,
      ),
    ];
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _totalXp = prefs.getInt('total_xp') ?? 0;
      _level = prefs.getInt('user_level') ?? 1;
      _discoveredArtifacts = prefs.getInt('total_artifacts') ?? 0;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _saveToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('total_xp', _totalXp);
      await prefs.setInt('user_level', _level);
      await prefs.setInt('total_artifacts', _discoveredArtifacts);
    } catch (_) {}
  }

  // ─── Tour Control ─────────────────────
  void startTour(String museumId, String museumName, List<Artifact> museumArtifacts) {
    _isTourActive = true;
    _activeMuseumId = museumId;
    _activeMuseumName = museumName;
    _tourStartTime = DateTime.now();
    _sessionXp = 0;
    _visitedArtifacts.clear();
    _recentAchievements.clear();
    
    // Initialize dynamic missions for the new tour
    _initMissions(museumArtifacts);
    
    for (var m in _missions) {
      m.isCompleted = false;
    }
    notifyListeners();
  }

  void endTour() {
    _isTourActive = false;
    _saveToPrefs();
    notifyListeners();
  }

  // ─── XP & Discovery ───────────────────
  void addXp(int amount, {String? reason}) {
    _totalXp += amount;
    _sessionXp += amount;
    _updateLevel();
    notifyListeners();
  }

  void _updateLevel() {
    final newLevel = (_totalXp ~/ 500) + 1;
    if (newLevel > _level) {
      _level = newLevel;
      _checkLevelAchievement();
    }
  }

  bool discoverArtifact(String artifactId) {
    if (_visitedArtifacts.contains(artifactId)) return false;
    _visitedArtifacts.add(artifactId);
    _discoveredArtifacts++;
    addXp(50, reason: 'اكتشاف قطعة أثرية');
    _checkDiscoveryAchievements();
    
    // Check if any missions are linked to this artifact
    for (var mission in _missions) {
      if (!mission.isCompleted && mission.targetArtifactId == artifactId) {
        completeMission(mission.id);
      }
    }

    // Check first discovery
    if (_visitedArtifacts.length == 1) {
      unlockAchievement('a1');
    }
    if (_visitedArtifacts.length >= 5) {
      unlockAchievement('a2');
    }
    notifyListeners();
    return true;
  }

  void completeMission(String missionId) {
    final mission = _missions.firstWhere((m) => m.id == missionId, orElse: () => _missions.first);
    if (!mission.isCompleted) {
      mission.isCompleted = true;
      _completedMissions++;
      addXp(mission.xpReward, reason: mission.title);
      // Check if all missions done
      if (_missions.every((m) => m.isCompleted)) {
        unlockAchievement('a4');
      }
      notifyListeners();
    }
  }

  void unlockAchievement(String achievementId) {
    final achievement = _achievements.firstWhere((a) => a.id == achievementId, orElse: () => _achievements.first);
    if (!achievement.isUnlocked) {
      achievement.isUnlocked = true;
      achievement.unlockedAt = DateTime.now();
      _recentAchievements.add(achievement.title);
      addXp(achievement.xpReward, reason: 'إنجاز: ${achievement.title}');
      notifyListeners();
    }
  }

  void _checkDiscoveryAchievements() {
    if (_visitedArtifacts.length >= 10) {
      unlockAchievement('a5');
    }
  }

  void _checkLevelAchievement() {
    if (_level >= 5) {
      unlockAchievement('a6');
    }
  }
}
