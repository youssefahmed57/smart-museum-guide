import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../providers/app_provider.dart';
import '../../core/providers/tour_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/glass_container.dart';
import '../../shared/widgets/glow_button.dart';
import '../../shared/widgets/xp_badge.dart';
import '../../models.dart';

class TourInteractiveScreen extends StatefulWidget {
  final String museumId;
  final String museumName;

  const TourInteractiveScreen({
    super.key,
    required this.museumId,
    required this.museumName,
  });

  @override
  State<TourInteractiveScreen> createState() => _TourInteractiveScreenState();
}

class _TourInteractiveScreenState extends State<TourInteractiveScreen>
    with TickerProviderStateMixin {
  static const _nfcChannel = MethodChannel('com.example.mobile_app/nfc');

  int _currentTab = 0;
  late AnimationController _pulseController;
  bool _nfcScanning = false;
  Artifact? _lastDiscoveredArtifact;
  bool _showDiscoveryCard = false;

  List<Artifact> _getArtifacts(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    return appProvider.artifacts.where((a) => a.museumId == widget.museumId).toList();
  }

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    // استمع لل NFC tags من MainActivity
    _nfcChannel.setMethodCallHandler(_onNfcMethod);
  }

  @override
  void dispose() {
    _nfcChannel.setMethodCallHandler(null);
    _pulseController.dispose();
    super.dispose();
  }

  Future<dynamic> _onNfcMethod(MethodCall call) async {
    if (call.method == 'onNfcTagDiscovered' && _nfcScanning && mounted) {
      final String uid = call.arguments as String;
      await _handleNfcUid(uid);
    }
  }

  void _startNfcScan() {
    if (_nfcScanning) return;
    setState(() => _nfcScanning = true);
    HapticFeedback.mediumImpact();
    // الـ NFC هيوصل تلقائياً من MainActivity عبر MethodChannel
  }

  Future<void> _handleNfcUid(String uid) async {
    if (!mounted) return;
    final tourProvider = Provider.of<TourProvider>(context, listen: false);
    final appProvider  = Provider.of<AppProvider>(context, listen: false);
    final museumArtifacts = _getArtifacts(context);

    // 1. بحث محلي أولاً
    Artifact? artifact = museumArtifacts.cast<Artifact?>().firstWhere(
      (a) => a?.nfcTagId != null && a!.nfcTagId!.toUpperCase() == uid.toUpperCase(),
      orElse: () => null,
    );

    // 2. fallback: سأل السيرفر
    artifact ??= await appProvider.apiService.identifyByNfc(
      uid,
      lang: appProvider.language == Language.ar ? 'ar' : 'en',
    );

    if (!mounted) return;
    if (artifact != null) {
      _unlockArtifact(artifact, tourProvider);
    } else {
      setState(() => _nfcScanning = false);
    }
  }


  void _unlockArtifact(Artifact artifact, TourProvider tourProvider) {
    if (!mounted) return;
    HapticFeedback.heavyImpact();
    tourProvider.discoverArtifact(artifact.id);

    setState(() {
      _lastDiscoveredArtifact = artifact;
      _nfcScanning = false;
      _showDiscoveryCard = true;
    });

    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) setState(() => _showDiscoveryCard = false);
    });
  }

  void _completeMission(String missionId, TourProvider tourProvider) {
    HapticFeedback.lightImpact();
    tourProvider.completeMission(missionId);
  }

  void _endTour() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('إنهاء الجولة؟', style: AppTextStyles.headlineMedium),
        content: Text('هل أنت متأكد من إنهاء الجولة؟', style: AppTextStyles.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('إلغاء', style: AppTextStyles.labelMedium.copyWith(color: AppColors.textHint)),
          ),
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
              Provider.of<TourProvider>(context, listen: false).endTour();
              Navigator.of(context).pushReplacementNamed('/tour-completion');
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: AppColors.goldGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('إنهاء', style: AppTextStyles.labelMedium.copyWith(color: AppColors.bgPrimary)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: Consumer<TourProvider>(
        builder: (context, tourProvider, _) {
          return Stack(
            children: [
              // المحتوى الرئيسي
              Column(
                children: [
                  _buildTourHeader(tourProvider),
                  Expanded(child: _buildTabContent(tourProvider)),
                  _buildTourBottomNav(),
                ],
              ),

              // بطاقة الاكتشاف
              if (_showDiscoveryCard)
                _buildDiscoveryOverlay(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTourHeader(TourProvider tourProvider) {
    final artifacts = _getArtifacts(context);
    final discovered = artifacts.where((a) => tourProvider.visitedArtifacts.contains(a.id)).length;
    final total = artifacts.length > 0 ? artifacts.length : 1;
    final progress = discovered / total;

    return SafeArea(
      bottom: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        decoration: BoxDecoration(
          color: AppColors.bgSecondary,
          border: Border(bottom: BorderSide(color: AppColors.divider, width: 0.5)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.museumName, style: AppTextStyles.labelLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text('وضع الجولة التفاعلية', style: AppTextStyles.captionText.copyWith(color: AppColors.goldPrimary)),
                  ],
                ),
                const Spacer(),
                XpBadge(xp: tourProvider.sessionXp),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _endTour,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.error.withOpacity(0.3)),
                    ),
                    child: Text('إنهاء', style: AppTextStyles.captionText.copyWith(color: AppColors.error)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: LinearPercentIndicator(
                    lineHeight: 6,
                    percent: progress.clamp(0.0, 1.0),
                    backgroundColor: AppColors.divider,
                    linearGradient: AppColors.goldGradient,
                    barRadius: const Radius.circular(3),
                    padding: EdgeInsets.zero,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '$discovered/$total قطعة',
                  style: AppTextStyles.captionText.copyWith(color: AppColors.goldPrimary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabContent(TourProvider tourProvider) {
    switch (_currentTab) {
      case 0:
        return _buildMapTab(tourProvider);
      case 1:
        return _buildMissionsTab(tourProvider);
      case 2:
        return _buildScannerTab(tourProvider);
      case 3:
        return _buildRewardsTab(tourProvider);
      default:
        return const SizedBox();
    }
  }

  // ─── خريطة المتحف ─────────────────────────────
  Widget _buildMapTab(TourProvider tourProvider) {
    final artifacts = _getArtifacts(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('خريطة المتحف', style: AppTextStyles.sectionTitle),
          const SizedBox(height: 16),
          Container(
            height: 280,
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.divider),
            ),
            child: Stack(
              children: [
                // خلفية الخريطة
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: GridPaper(
                    color: AppColors.divider.withOpacity(0.3),
                    child: Container(),
                  ),
                ),
                // قاعات المتحف
                ..._buildHallMarkers(artifacts, tourProvider.visitedArtifacts),
                // موقع المستخدم
                Positioned(
                  right: 80,
                  bottom: 60,
                  child: AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, _) => Container(
                      width: 20 + _pulseController.value * 8,
                      height: 20 + _pulseController.value * 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.info.withOpacity(0.2 + _pulseController.value * 0.2),
                        border: Border.all(color: AppColors.info, width: 2),
                      ),
                      child: const Center(child: Text('📍', style: TextStyle(fontSize: 10))),
                    ),
                  ),
                ),
                // مفتاح الخريطة
                Positioned(
                  bottom: 12,
                  left: 12,
                  child: Row(
                    children: [
                      _legendItem(AppColors.goldPrimary, 'مكتشفة'),
                      const SizedBox(width: 10),
                      _legendItem(AppColors.divider, 'غير مكتشفة'),
                      const SizedBox(width: 10),
                      _legendItem(AppColors.info, 'موقعك'),
                    ],
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 200.ms),

          const SizedBox(height: 20),

          Text('القطع الأثرية', style: AppTextStyles.sectionTitle),
          const SizedBox(height: 12),
          ...artifacts.map((a) => _buildArtifactItem(a, tourProvider.visitedArtifacts.contains(a.id))),
        ],
      ),
    );
  }

  List<Widget> _buildHallMarkers(List<Artifact> artifacts, Set<String> visited) {
    return artifacts.map((artifact) {
      final hash1 = artifact.id.hashCode.abs();
      final hash2 = (artifact.id.hashCode * 31).abs();
      final rightPos = 20.0 + (hash1 % 160);
      final topPos = 20.0 + (hash2 % 180);
      final isDiscovered = visited.contains(artifact.id);

      return Positioned(
        right: rightPos,
        top: topPos,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isDiscovered ? AppColors.goldPrimary.withOpacity(0.2) : AppColors.bgSurface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isDiscovered ? AppColors.goldPrimary : AppColors.divider,
                ),
              ),
              child: const Text(
                '🗿',
                style: TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              artifact.locationInMuseum ?? '',
              style: AppTextStyles.captionText.copyWith(fontSize: 8),
            ),
          ],
        ),
      );
    }).toList();
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(shape: BoxShape.circle, color: color)),
        const SizedBox(width: 4),
        Text(label, style: AppTextStyles.captionText.copyWith(fontSize: 9)),
      ],
    );
  }

  Widget _buildArtifactItem(Artifact artifact, bool isDiscovered) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDiscovered ? AppColors.goldSoft : AppColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDiscovered ? AppColors.goldPrimary.withOpacity(0.4) : AppColors.divider),
      ),
      child: Row(
        children: [
          const Text('🗿', style: TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(artifact.name.ar, style: AppTextStyles.labelMedium),
                Text(artifact.locationInMuseum ?? 'مجهول', style: AppTextStyles.captionText),
              ],
            ),
          ),
          if (isDiscovered)
            const XpBadge(xp: 50)
          else
            const Icon(Icons.lock_outline, color: AppColors.textHint, size: 18),
        ],
      ),
    );
  }

  // ─── المهام ──────────────────────────────────
  Widget _buildMissionsTab(TourProvider tourProvider) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('المهام', style: AppTextStyles.sectionTitle),
        const SizedBox(height: 6),
        Text('أكمل المهام لكسب XP', style: AppTextStyles.bodySmall),
        const SizedBox(height: 16),
        ...tourProvider.missions.asMap().entries.map((e) {
          final mission = e.value;
          return GestureDetector(
            onTap: mission.isCompleted ? null : () => _completeMission(mission.id, tourProvider),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: mission.isCompleted ? AppColors.success.withOpacity(0.08) : AppColors.bgCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: mission.isCompleted ? AppColors.success.withOpacity(0.4) : AppColors.divider,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: mission.isCompleted ? AppColors.success.withOpacity(0.1) : AppColors.bgSurface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(child: Text(mission.icon, style: const TextStyle(fontSize: 22))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(mission.title, style: AppTextStyles.labelMedium),
                        Text(mission.description, style: AppTextStyles.captionText, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  mission.isCompleted
                      ? const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 24)
                      : XpBadge(xp: mission.xpReward, showPlus: true),
                ],
              ),
            ).animate().fadeIn(delay: Duration(milliseconds: e.key * 100)),
          );
        }),
      ],
    );
  }

  // ─── ماسح NFC ─────────────────────────────────
  Widget _buildScannerTab(TourProvider tourProvider) {
    final artifacts = _getArtifacts(context);
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('ماسح NFC', style: AppTextStyles.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'اقترب من القطعة الأثرية لاكتشاف قصتها',
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 50),
            // حلقة الماسح المتحركة
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, _) {
                return GestureDetector(
                  onTap: _nfcScanning ? null : _startNfcScan,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 200 + _pulseController.value * 30,
                        height: 200 + _pulseController.value * 30,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.goldPrimary.withOpacity(0.2 + _pulseController.value * 0.2),
                          ),
                        ),
                      ),
                      Container(
                        width: 160 + _pulseController.value * 15,
                        height: 160 + _pulseController.value * 15,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.goldPrimary.withOpacity(0.3 + _pulseController.value * 0.2),
                          ),
                        ),
                      ),
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.goldGradient,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.goldPrimary.withOpacity(0.4 + _pulseController.value * 0.3),
                              blurRadius: 30 + _pulseController.value * 20,
                            ),
                          ],
                        ),
                        child: Center(
                          child: _nfcScanning
                              ? const CircularProgressIndicator(color: AppColors.bgPrimary, strokeWidth: 3)
                              : const Text('📡', style: TextStyle(fontSize: 50)),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 30),
            Text(
              _nfcScanning ? 'جارٍ المسح...' : 'اضغط للمسح اليدوي',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.goldPrimary),
            ),
            const SizedBox(height: 40),
            // القطع المكتشفة
            GlassContainer(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _scannerStat('🗿', '${artifacts.where((a) => tourProvider.visitedArtifacts.contains(a.id)).length}', 'مكتشفة'),
                  _scannerStat('🔒', '${artifacts.where((a) => !tourProvider.visitedArtifacts.contains(a.id)).length}', 'متبقية'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _scannerStat(String emoji, String value, String label) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 24)),
        Text(value, style: AppTextStyles.headlineMedium.copyWith(color: AppColors.goldPrimary)),
        Text(label, style: AppTextStyles.captionText),
      ],
    );
  }

  // ─── المكافآت ─────────────────────────────────
  Widget _buildRewardsTab(TourProvider tourProvider) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // XP Card
        GoldGlassContainer(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              const Text('⚡', style: TextStyle(fontSize: 36)),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('نقاط الجلسة', style: AppTextStyles.captionText),
                  Text('${tourProvider.sessionXp} XP', style: AppTextStyles.priceText),
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('المستوى', style: AppTextStyles.captionText),
                  Text(tourProvider.levelTitle, style: AppTextStyles.labelMedium.copyWith(color: AppColors.goldPrimary)),
                ],
              ),
            ],
          ),
        ).animate().fadeIn(delay: 200.ms),

        const SizedBox(height: 20),
        Text('الإنجازات', style: AppTextStyles.sectionTitle),
        const SizedBox(height: 12),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 0.8,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: tourProvider.achievements.length,
          itemBuilder: (context, index) {
            final a = tourProvider.achievements[index];
            return AchievementBadge(
              icon: a.icon,
              title: a.title,
              isUnlocked: a.isUnlocked,
            ).animate().fadeIn(delay: Duration(milliseconds: index * 80));
          },
        ),
      ],
    );
  }

  // ─── Tour Bottom Nav ──────────────────────────
  Widget _buildTourBottomNav() {
    final tabs = [
      {'icon': Icons.map_rounded, 'label': 'الخريطة'},
      {'icon': Icons.task_alt_rounded, 'label': 'المهام'},
      {'icon': Icons.nfc_rounded, 'label': 'الماسح'},
      {'icon': Icons.emoji_events_rounded, 'label': 'المكافآت'},
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        border: Border(top: BorderSide(color: AppColors.goldPrimary.withOpacity(0.2), width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: tabs.asMap().entries.map((e) {
              final isActive = _currentTab == e.key;
              final tab = e.value;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _currentTab = e.key),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 40,
                        height: 36,
                        decoration: BoxDecoration(
                          color: isActive ? AppColors.goldPrimary.withOpacity(0.15) : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          tab['icon'] as IconData,
                          color: isActive ? AppColors.goldPrimary : AppColors.inactiveNav,
                          size: 22,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        tab['label'] as String,
                        style: AppTextStyles.navLabel.copyWith(
                          color: isActive ? AppColors.goldPrimary : AppColors.inactiveNav,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  // ─── Discovery Overlay ────────────────────────
  Widget _buildDiscoveryOverlay() {
    if (_lastDiscoveredArtifact == null) return const SizedBox();
    
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      bottom: 0,
      child: GestureDetector(
        onTap: () => setState(() => _showDiscoveryCard = false),
        child: Container(
          color: Colors.black.withOpacity(0.6),
          child: Center(
            child: GestureDetector(
              onTap: () {}, // منع إغلاق النافذة عند الضغط على الكارت نفسه
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 40),
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.goldPrimary, width: 2),
                  boxShadow: [BoxShadow(color: AppColors.goldGlow, blurRadius: 40, spreadRadius: 5)],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // صورة القطعة الأثرية
                    ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(22),
                        topRight: Radius.circular(22),
                      ),
                      child: Image(
                        image: _lastDiscoveredArtifact!.imageProvider,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          const Text('🎉', style: TextStyle(fontSize: 40)).animate().scale(curve: Curves.elasticOut),
                          const SizedBox(height: 8),
                          Text('تم الاكتشاف!', style: AppTextStyles.headlineLarge.copyWith(color: AppColors.goldPrimary)),
                          const SizedBox(height: 8),
                          Text(
                            _lastDiscoveredArtifact!.name.ar, 
                            style: AppTextStyles.bodyLarge, 
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          XpBadge(xp: 50, showPlus: true),
                          const SizedBox(height: 24),
                          // زرار عرض التفاصيل
                          GlowButton(
                            text: 'عرض التفاصيل',
                            onTap: () {
                              setState(() => _showDiscoveryCard = false);
                              Navigator.pushNamed(
                                context, 
                                '/artifact', 
                                arguments: _lastDiscoveredArtifact,
                              );
                            },
                          ),
                          const SizedBox(height: 12),
                          GestureDetector(
                            onTap: () => setState(() => _showDiscoveryCard = false),
                            child: Text('إغلاق', style: AppTextStyles.captionText),
                          ),
                        ],
                      ),
                    ),
                  ],
                ).animate().scale(curve: Curves.elasticOut),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
