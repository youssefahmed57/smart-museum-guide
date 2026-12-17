import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_strings.dart';

class TourSession {
  final String museumId;
  final String museumName;
  final DateTime startTime;
  List<String> discoveredExhibits;
  List<String> completedMissions;
  int totalXp;
  bool isActive;

  TourSession({
    required this.museumId,
    required this.museumName,
    required this.startTime,
    List<String>? discoveredExhibits,
    List<String>? completedMissions,
    this.totalXp = 0,
    this.isActive = true,
  })  : discoveredExhibits = discoveredExhibits != null ? List.from(discoveredExhibits) : [],
        completedMissions = completedMissions != null ? List.from(completedMissions) : [];

  Duration get elapsed => DateTime.now().difference(startTime);

  double get progressPercent {
    final total = AppStrings.missionsList.length;
    if (total == 0) return 0;
    return completedMissions.length / total;
  }
}

class TourProvider extends ChangeNotifier {
  // ── XP & Level ──────────────────────────
  int _totalXp = 0;
  int _level = 1;
  String _levelTitle = 'مستكشف مبتدئ';

  // ── Achievements ─────────────────────────
  List<String> _unlockedAchievements = [];
  String? _latestAchievement;

  // ── Active Tour Session ──────────────────
  TourSession? _activeSession;
  bool _isNfcScanning = false;
  Map<String, dynamic>? _lastScannedExhibit;

  // ── Missions ─────────────────────────────
  List<Map<String, dynamic>> get allMissions => AppStrings.missionsList;
  List<Map<String, dynamic>> get achievements => AppStrings.achievementsList;

  // ── Getters ──────────────────────────────
  int get totalXp => _totalXp;
  int get xp => _totalXp; // alias for screens using .xp
  int get level => _level;
  String get levelTitle => _levelTitle;
  List<String> get unlockedAchievements => _unlockedAchievements;
  List<String> get unlockedBadges => _unlockedAchievements; // alias for achievements_screen
  String? get latestAchievement => _latestAchievement;
  TourSession? get activeSession => _activeSession;
  bool get hasTourActive => _activeSession != null && _activeSession!.isActive;
  bool get isNfcScanning => _isNfcScanning;
  Map<String, dynamic>? get lastScannedExhibit => _lastScannedExhibit;

  // Scanned artifact IDs (discoveredExhibits of active session)
  List<String> get scannedArtifactIds =>
      _activeSession?.discoveredExhibits ?? [];

  // Tour progress as 0.0–1.0
  double get progressPercentage =>
      _activeSession?.progressPercent ?? 0.0;

  List<Map<String, dynamic>> get completedMissions {
    if (_activeSession == null) return [];
    return allMissions
        .where((m) => _activeSession!.completedMissions.contains(m['id']))
        .toList();
  }

  List<Map<String, dynamic>> get pendingMissions {
    if (_activeSession == null) return allMissions;
    return allMissions
        .where((m) => !_activeSession!.completedMissions.contains(m['id']))
        .toList();
  }

  // ── Init ─────────────────────────────────
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _totalXp = prefs.getInt('total_xp') ?? 0;
    _unlockedAchievements =
        prefs.getStringList('unlocked_achievements') ?? [];
    _updateLevel();
    notifyListeners();
  }

  // ── Start Tour ───────────────────────────
  void startTour({String museumId = 'default', String museumName = 'Museum'}) {
    _activeSession = TourSession(
      museumId: museumId,
      museumName: museumName,
      startTime: DateTime.now(),
    );
    _latestAchievement = null;
    _lastScannedExhibit = null;
    notifyListeners();
  }

  // ── Scan Artifact (by ID) ─────────────────
  Future<void> scanArtifact(String artifactId) async {
    await onExhibitScanned({'id': artifactId});
  }

  // ── End Tour ─────────────────────────────
  TourSession? endTour() {
    if (_activeSession == null) return null;
    _activeSession!.isActive = false;
    final session = _activeSession;
    _saveXp();
    notifyListeners();
    return session;
  }

  // ── NFC Scan ─────────────────────────────
  void setNfcScanning(bool scanning) {
    _isNfcScanning = scanning;
    notifyListeners();
  }

  Future<void> onExhibitScanned(Map<String, dynamic> exhibit) async {
    if (_activeSession == null) return;

    final exhibitId = exhibit['id']?.toString() ?? exhibit['_id']?.toString() ?? '';
    _lastScannedExhibit = exhibit;

    // Check if already discovered
    if (!_activeSession!.discoveredExhibits.contains(exhibitId)) {
      _activeSession!.discoveredExhibits.add(exhibitId);
      await addXp(50, reason: 'اكتشاف قطعة أثرية');
    }

    _isNfcScanning = false;
    notifyListeners();
  }

  // ── Complete Mission ──────────────────────
  Future<void> completeMission(String missionId) async {
    if (_activeSession == null) return;
    if (_activeSession!.completedMissions.contains(missionId)) return;

    final mission = allMissions.firstWhere(
      (m) => m['id'] == missionId,
      orElse: () => {},
    );
    if (mission.isEmpty) return;

    _activeSession!.completedMissions.add(missionId);
    final xp = mission['xp'] as int? ?? 50;
    await addXp(xp, reason: 'إتمام مهمة: ${mission['title']}');

    // Check achievements after mission
    _checkAchievements();
    notifyListeners();
  }

  // ── Add XP ───────────────────────────────
  Future<void> addXp(int amount, {String? reason}) async {
    _totalXp += amount;
    if (_activeSession != null) {
      _activeSession!.totalXp += amount;
    }
    _updateLevel();
    await _saveXp();
    notifyListeners();
  }

  // ── Check Achievements ────────────────────
  void _checkAchievements() {
    for (final achievement in achievements) {
      final id = achievement['id'] as String;
      if (_unlockedAchievements.contains(id)) continue;

      bool shouldUnlock = false;

      switch (id) {
        case 'first_visit':
          shouldUnlock = _activeSession != null;
          break;
        case 'artifact_hunter':
          shouldUnlock =
              (_activeSession?.discoveredExhibits.length ?? 0) >= 10;
          break;
        case 'nfc_master':
          shouldUnlock =
              (_activeSession?.discoveredExhibits.length ?? 0) >= 5;
          break;
        case 'pro_archaeologist':
          // Needs cross-session tracking — simplified here
          shouldUnlock = _totalXp >= 1500;
          break;
        case 'speed_explorer':
          final elapsed = _activeSession?.elapsed.inMinutes ?? 999;
          final missionsCount = _activeSession?.completedMissions.length ?? 0;
          shouldUnlock = elapsed < 60 && missionsCount >= 3;
          break;
      }

      if (shouldUnlock) {
        _unlockedAchievements.add(id);
        _latestAchievement = achievement['title'] as String?;
        _saveAchievements();
      }
    }
  }

  void unlockAchievement(String id) {
    if (_unlockedAchievements.contains(id)) return;
    _unlockedAchievements.add(id);
    final ach = achievements.firstWhere(
      (a) => a['id'] == id,
      orElse: () => {},
    );
    if (ach.isNotEmpty) {
      _latestAchievement = ach['title'] as String?;
    }
    _saveAchievements();
    notifyListeners();
  }

  void clearLatestAchievement() {
    _latestAchievement = null;
    notifyListeners();
  }

  // ── Level System ─────────────────────────
  void _updateLevel() {
    for (final lvl in AppStrings.explorerLevels.reversed) {
      if (_totalXp >= (lvl['minXp'] as int)) {
        _level = lvl['level'] as int;
        _levelTitle = lvl['title'] as String;
        break;
      }
    }
  }

  int get xpToNextLevel {
    final nextLevels = AppStrings.explorerLevels
        .where((l) => (l['level'] as int) > _level)
        .toList();
    if (nextLevels.isEmpty) return 0;
    return (nextLevels.first['minXp'] as int) - _totalXp;
  }

  double get levelProgress {
    final current = AppStrings.explorerLevels
        .firstWhere((l) => (l['level'] as int) == _level, orElse: () => {});
    final next = AppStrings.explorerLevels
        .where((l) => (l['level'] as int) > _level)
        .toList();
    if (current.isEmpty || next.isEmpty) return 1.0;
    final minXp = current['minXp'] as int;
    final maxXp = next.first['minXp'] as int;
    if (maxXp == minXp) return 1.0;
    return (_totalXp - minXp) / (maxXp - minXp);
  }

  // ── Persistence ───────────────────────────
  Future<void> _saveXp() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('total_xp', _totalXp);
  }

  Future<void> _saveAchievements() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('unlocked_achievements', _unlockedAchievements);
  }
}
