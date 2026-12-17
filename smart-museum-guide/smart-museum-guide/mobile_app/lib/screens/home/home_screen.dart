import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/app_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/glass_container.dart';
import '../../shared/widgets/glow_button.dart';
import '../../shared/widgets/skeleton_loader.dart';
import '../../models.dart';
import '../museums/museums_list_screen.dart';
import '../booking/my_bookings_screen.dart';
import '../profile/profile_screen.dart';
import '../museums/museum_details_screen.dart';
import '../artifacts/artifact_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentNavIndex = 0;
  final PageController _bannerController = PageController();
  int _currentBanner = 0;

  final List<Map<String, String>> _categories = [
    {'emoji': '𓂀', 'name': 'فرعوني', 'id': 'pharaonic'},
    {'emoji': '🕌', 'name': 'إسلامي', 'id': 'islamic'},
    {'emoji': '🏛️', 'name': 'روماني', 'id': 'roman'},
    {'emoji': '✝️', 'name': 'قبطي', 'id': 'coptic'},
  ];

  @override
  void initState() {
    super.initState();
    _startBannerAutoPlay();
  }

  void _startBannerAutoPlay() {
    Future.delayed(const Duration(seconds: 4), () {
      if (!mounted) return;
      if (_bannerController.hasClients) {
        final next = (_currentBanner + 1) % 3;
        _bannerController.animateToPage(
          next,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
        );
      }
      _startBannerAutoPlay();
    });
  }

  @override
  void dispose() {
    _bannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: IndexedStack(
          index: _currentNavIndex,
          children: [
            _buildHomeTab(),
            _buildMuseumsTab(),
            _buildTicketsTab(),
            _buildProfileTab(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).pushNamed('/scanner'),
        backgroundColor: AppColors.goldPrimary,
        elevation: 8,
        child: const Icon(Icons.nfc, color: Colors.black, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildHomeTab() {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        return RefreshIndicator(
          color: AppColors.goldPrimary,
          backgroundColor: AppColors.bgCard,
          onRefresh: () => provider.loadMuseums(),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(provider)),
              SliverToBoxAdapter(child: _buildSearchBar()),
              SliverToBoxAdapter(child: _buildHeroBanner(provider)),
              SliverToBoxAdapter(child: _buildCategories()),
              SliverToBoxAdapter(child: _buildQuickActions(provider)),
              SliverToBoxAdapter(child: _buildSuggestedMuseums(provider)),
              SliverToBoxAdapter(child: _buildTopExhibits(provider)),
              SliverToBoxAdapter(child: _buildVisitorReviews()),
              SliverToBoxAdapter(child: _buildDidYouKnow()),
              if (provider.lastBooking != null)
                SliverToBoxAdapter(child: _buildActiveTicket(provider)),
              const SliverToBoxAdapter(child: SizedBox(height: 30)),
            ],
          ),
        );
      },
    );
  }

  // ─── Header ─────────────────────────────────
  Widget _buildHeader(AppProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: [
          // أيقونة الإشعارات
          GlowIconButton(
            icon: Icons.notifications_outlined,
            onTap: () {},
          ),

          const Spacer(),

          // اسم المستخدم
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                _getGreeting(),
                style: AppTextStyles.captionText,
              ),
              Text(
                provider.currentUser?.name ?? 'مستكشفنا',
                style: AppTextStyles.headlineSmall,
              ),
            ],
          ),

          const Spacer(),

          // صورة المستخدم
          Stack(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.goldGradient,
                  boxShadow: [
                    BoxShadow(color: AppColors.goldGlow, blurRadius: 12),
                  ],
                ),
                child: const Center(
                  child: Text('👤', style: TextStyle(fontSize: 20)),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.bgPrimary, width: 2),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.2, end: 0);
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return '🌅 صباح الخير';
    if (hour < 17) return '☀️ مساء النور';
    return '🌙 مساء الخير';
  }

  // ─── Search Bar ───────────────────────────────
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: GestureDetector(
        onTap: () {},
        child: Container(
          height: 50,
          decoration: BoxDecoration(
            color: AppColors.bgSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            children: [
              const SizedBox(width: 14),
              const Icon(Icons.search, color: AppColors.iconDefault, size: 20),
              const SizedBox(width: 10),
              Text(
                'ابحث عن متحف أو قطعة أثرية...',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textHint),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0);
  }

  // ─── Hero Banner ──────────────────────────────
  Widget _buildHeroBanner(AppProvider provider) {
    final museums = provider.museums.take(3).toList();
    final bannerData = [
      {'title': 'المتحف المصري الكبير', 'subtitle': 'تحفة معمارية تحمل تاريخ ٥٠٠٠ سنة', 'emoji': '🏛️'},
      {'title': 'متحف الحضارة', 'subtitle': 'رحلة عبر تاريخ مصر من العصر الحجري حتى اليوم', 'emoji': '🗿'},
      {'title': 'متحف الأقصر', 'subtitle': 'جواهر الحضارة الفرعونية في قلب الأقصر', 'emoji': '👑'},
    ];

    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: SizedBox(
        height: 220,
        child: PageView.builder(
          controller: _bannerController,
          itemCount: bannerData.length,
          onPageChanged: (i) => setState(() => _currentBanner = i),
          itemBuilder: (context, index) {
            final data = bannerData[index];
            final museum = index < museums.length ? museums[index] : null;
            return _buildBannerItem(data, museum, index);
          },
        ),
      ),
    ).animate().fadeIn(delay: 300.ms);
  }

  Widget _buildBannerItem(Map<String, String> data, Museum? museum, int index) {
    return GestureDetector(
      onTap: museum != null
          ? () => Navigator.of(context).pushNamed('/museum-details', arguments: museum.id)
          : null,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: [
              [const Color(0xFF1A1008), const Color(0xFF0A1520)][index % 2],
              AppColors.bgCard,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: AppColors.goldPrimary.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(color: AppColors.goldGlow, blurRadius: 20, spreadRadius: 0),
          ],
        ),
        child: Stack(
          children: [
            // صورة المتحف
            if (museum != null && museum.imageUrl.startsWith('http'))
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: CachedNetworkImage(
                  imageUrl: museum.imageUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  placeholder: (_, __) => Container(color: AppColors.bgCard),
                  errorWidget: (_, __, ___) => _buildBannerPlaceholder(data),
                ),
              )
            else
              _buildBannerPlaceholder(data),

            // تأثير التظليل
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  colors: [Colors.transparent, AppColors.bgPrimary.withOpacity(0.85)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),

            // المحتوى النصي
            Positioned(
              bottom: 20,
              right: 20,
              left: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.goldPrimary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.goldPrimary.withOpacity(0.4)),
                    ),
                    child: Text(
                      'مميز',
                      style: AppTextStyles.labelSmall.copyWith(color: AppColors.goldPrimary),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    museum?.name.ar ?? data['title']!,
                    style: AppTextStyles.headlineMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    museum?.description.ar ?? data['subtitle']!,
                    style: AppTextStyles.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // زر الاستكشاف
            Positioned(
              top: 16,
              left: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  gradient: AppColors.goldGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'استكشف',
                  style: AppTextStyles.labelSmall.copyWith(color: AppColors.bgPrimary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBannerPlaceholder(Map<String, String> data) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: AppColors.bgCard,
      ),
      child: Center(
        child: Text(data['emoji']!, style: const TextStyle(fontSize: 80)),
      ),
    );
  }

  // ─── Categories ──────────────────────────────
  Widget _buildCategories() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('استكشف حسب الحقبة', style: AppTextStyles.sectionTitle),
          const SizedBox(height: 16),
          Row(
            children: _categories.map((cat) {
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _currentNavIndex = 1),
                  child: Container(
                    margin: EdgeInsets.only(
                      left: _categories.indexOf(cat) < _categories.length - 1 ? 8 : 0,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.bgSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Column(
                      children: [
                        Text(cat['emoji']!, style: const TextStyle(fontSize: 22)),
                        const SizedBox(height: 6),
                        Text(cat['name']!, style: AppTextStyles.labelSmall),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms);
  }

  // ─── Quick Actions ────────────────────────────
  Widget _buildQuickActions(AppProvider provider) {
    List<Map<String, dynamic>> actions;
    if (provider.isInMuseum) {
      actions = [
        {'icon': Icons.play_arrow_rounded, 'label': 'ابدأ جولة', 'color': const Color(0xFF2ECC71), 'route': '/tour-started'},
        {'icon': Icons.confirmation_number_rounded, 'label': 'تذاكري', 'color': const Color(0xFFE74C3C), 'route': '/my-tickets'},
        {'icon': Icons.person_rounded, 'label': 'حسابي', 'color': const Color(0xFF3498DB), 'route': '/profile'},
        {'icon': Icons.help_outline_rounded, 'label': 'الدعم', 'color': AppColors.goldPrimary, 'route': '/help'},
      ];
    } else {
      actions = [
        {'icon': Icons.calendar_today_rounded, 'label': 'احجز تذكرة', 'color': AppColors.goldPrimary, 'route': '/museums'},
        {'icon': Icons.confirmation_number_rounded, 'label': 'تذاكري', 'color': const Color(0xFFE74C3C), 'route': '/my-tickets'},
        {'icon': Icons.person_rounded, 'label': 'حسابي', 'color': const Color(0xFF3498DB), 'route': '/profile'},
        {'icon': Icons.help_outline_rounded, 'label': 'الدعم', 'color': const Color(0xFF9B59B6), 'route': '/help'},
      ];
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('إجراءات سريعة', style: AppTextStyles.sectionTitle),
          const SizedBox(height: 16),
          Row(
            children: actions.map((action) {
              final color = action['color'] as Color;
              final icon = action['icon'] as IconData;
              final route = action['route'] as String?;
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    if (route != null) {
                      if (route == '/museums') setState(() => _currentNavIndex = 1);
                      else if (route == '/my-tickets') setState(() => _currentNavIndex = 2);
                      else if (route == '/profile') setState(() => _currentNavIndex = 3);
                      else if (route == '/tour-started') {
                        if (provider.lastBooking != null) {
                          Navigator.of(context).pushNamed(route, arguments: {
                            'museumId': provider.lastBooking!.museumId,
                            'museumName': provider.lastBooking!.museumName,
                          });
                        }
                      }
                      else Navigator.of(context).pushNamed(route);
                    }
                  },
                  child: Container(
                    margin: EdgeInsets.only(
                      left: actions.indexOf(action) < actions.length - 1 ? 8 : 0,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: color.withOpacity(0.3)),
                    ),
                    child: Column(
                      children: [
                        Icon(icon, color: color, size: 26),
                        const SizedBox(height: 6),
                        Text(
                          action['label'] as String,
                          style: AppTextStyles.labelSmall.copyWith(color: color),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms);
  }

  // ─── Suggested Museums ────────────────────────
  Widget _buildSuggestedMuseums(AppProvider provider) {
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('أبرز المتاحف', style: AppTextStyles.sectionTitle),
                GestureDetector(
                  onTap: () => setState(() => _currentNavIndex = 1),
                  child: Text(
                    'عرض الكل',
                    style: AppTextStyles.labelSmall.copyWith(color: AppColors.goldPrimary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 230,
            child: provider.isLoading
                ? const MuseumListSkeleton()
                : provider.museums.isEmpty
                    ? Center(
                        child: Text('لا توجد متاحف متاحة حالياً',
                            style: AppTextStyles.bodyMedium))
                    : ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: provider.museums.length.clamp(0, 6),
                        separatorBuilder: (_, __) => const SizedBox(width: 14),
                        itemBuilder: (context, index) =>
                            _buildMuseumCard(provider.museums[index]),
                      ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 600.ms);
  }

  Widget _buildMuseumCard(Museum museum) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pushNamed('/museum-details', arguments: museum.id),
      child: Container(
        width: 190,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: AppColors.bgCard,
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // صورة المتحف
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: SizedBox(
                height: 130,
                width: double.infinity,
                child: museum.imageUrl.startsWith('http')
                    ? CachedNetworkImage(
                        imageUrl: museum.imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(color: AppColors.bgSurface),
                        errorWidget: (_, __, ___) => Container(
                          color: AppColors.bgSurface,
                          child: const Center(child: Text('🏛️', style: TextStyle(fontSize: 40))),
                        ),
                      )
                    : Container(
                        color: AppColors.bgSurface,
                        child: const Center(child: Text('🏛️', style: TextStyle(fontSize: 40))),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    museum.name.ar,
                    style: AppTextStyles.labelLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: AppColors.goldPrimary, size: 14),
                      const SizedBox(width: 3),
                      Text(
                        museum.rating.toStringAsFixed(1),
                        style: AppTextStyles.labelSmall.copyWith(color: AppColors.goldPrimary),
                      ),
                      const Spacer(),
                      Text(
                        '${museum.price.adult.toInt()} ج.م',
                        style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Top Exhibits & Reviews ─────────────────────────────
  Widget _buildTopExhibits(AppProvider provider) {
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('أبرز المعروضات', style: AppTextStyles.sectionTitle),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: provider.artifacts.isEmpty
                ? Center(child: Text('لا توجد معروضات متاحة', style: AppTextStyles.bodyMedium))
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: provider.artifacts.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 14),
                    itemBuilder: (context, index) {
                      final artifact = provider.artifacts[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => ArtifactDetailsScreen(artifact: artifact),
                          ));
                        },
                        child: Container(
                          width: 150,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: AppColors.bgCard,
                            border: Border.all(color: AppColors.divider),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                child: SizedBox(
                                  height: 120,
                                  width: double.infinity,
                                  child: artifact.images.isNotEmpty && artifact.images.first.startsWith('http')
                                      ? CachedNetworkImage(
                                          imageUrl: artifact.images.first,
                                          fit: BoxFit.cover,
                                          placeholder: (_, __) => Container(color: AppColors.bgSurface),
                                          errorWidget: (_, __, ___) => Container(
                                            color: AppColors.bgSurface,
                                            child: const Center(child: Text('🏺', style: TextStyle(fontSize: 40))),
                                          ),
                                        )
                                      : Container(
                                          color: AppColors.bgSurface,
                                          child: const Center(child: Text('🏺', style: TextStyle(fontSize: 40))),
                                        ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: Text(
                                  artifact.name.ar,
                                  style: AppTextStyles.labelMedium,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 650.ms);
  }

  Widget _buildVisitorReviews() {
    final reviews = [
      {
        'name': 'د. زاهي حواس',
        'role': 'خبير آثار',
        'rating': 5,
        'comment': 'تطبيق ممتاز يجعل من زيارة المتاحف تجربة تفاعلية مذهلة.'
      },
      {
        'name': 'أحمد حسن',
        'role': 'زائر',
        'rating': 4,
        'comment': 'تجربة رائعة وتطبيق سهل الاستخدام لحجز التذاكر واستكشاف المتاحف.'
      },
    ];

    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text('آراء الزوار والخبراء', style: AppTextStyles.sectionTitle),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 160,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: reviews.length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final review = reviews[index];
                return SizedBox(
                  width: 280,
                  child: GoldGlassContainer(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: AppColors.goldPrimary.withOpacity(0.2),
                              child: const Icon(Icons.person, color: AppColors.goldPrimary),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(review['name'] as String, style: AppTextStyles.labelMedium),
                                  Text(review['role'] as String, style: AppTextStyles.captionText),
                                ],
                              ),
                            ),
                            Row(
                              children: List.generate(review['rating'] as int, (i) => const Icon(Icons.star_rounded, color: AppColors.goldPrimary, size: 16)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          review['comment'] as String,
                          style: AppTextStyles.bodySmall,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 680.ms);
  }

  // ─── Did You Know ─────────────────────────────
  Widget _buildDidYouKnow() {
    final facts = [
      'المتحف المصري الكبير يضم أكثر من ١٠٠,٠٠٠ قطعة أثرية!',
      'بُني هرم خوفو قبل ٤,٥٠٠ سنة من الآن',
      'الهيروغليفية كانت تُكتب من اليمين لليسار',
    ];
    final fact = facts[DateTime.now().millisecond % facts.length];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: GoldGlassContainer(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            const Text('💡', style: TextStyle(fontSize: 28)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'هل تعلم؟',
                    style: AppTextStyles.labelMedium.copyWith(color: AppColors.goldPrimary),
                  ),
                  const SizedBox(height: 4),
                  Text(fact, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 700.ms);
  }

  // ─── Active Ticket ────────────────────────────
  Widget _buildActiveTicket(AppProvider provider) {
    final booking = provider.lastBooking!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: GlowCard(
        glowColor: AppColors.success,
        onTap: () => setState(() => _currentNavIndex = 2),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(child: Text('🎫', style: TextStyle(fontSize: 24))),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'تذكرة نشطة',
                      style: AppTextStyles.labelSmall.copyWith(color: AppColors.success),
                    ),
                    Text(booking.museumName, style: AppTextStyles.labelLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(booking.bookingDate.substring(0, 10), style: AppTextStyles.captionText),
                  ],
                ),
              ),
              const Icon(Icons.arrow_back_ios_rounded, color: AppColors.goldPrimary, size: 16),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: 800.ms).slideX(begin: 0.1, end: 0);
  }

  // ─── Tab Stubs ────────────────────────────────
  Widget _buildMuseumsTab() {
    return Navigator(
      onGenerateRoute: (_) => MaterialPageRoute(
        builder: (_) => const MuseumsListScreen(),
      ),
    );
  }

  Widget _buildTicketsTab() {
    return Navigator(
      onGenerateRoute: (_) => MaterialPageRoute(
        builder: (_) => const MyBookingsScreen(),
      ),
    );
  }

  Widget _buildProfileTab() {
    return Navigator(
      onGenerateRoute: (_) => MaterialPageRoute(
        builder: (_) => const ProfileScreen(),
      ),
    );
  }

  // ─── Bottom Navigation ─────────────────────────
  Widget _buildBottomNav() {
    final items = [
      {'icon': Icons.home_rounded, 'label': 'الرئيسية'},
      {'icon': Icons.account_balance_rounded, 'label': 'المتاحف'},
      {'icon': Icons.confirmation_number_rounded, 'label': 'التذاكر'},
      {'icon': Icons.person_rounded, 'label': 'حسابي'},
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        border: Border(top: BorderSide(color: AppColors.divider, width: 0.5)),
        boxShadow: [
          BoxShadow(
            color: AppColors.goldGlow.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: items.asMap().entries.map((e) {
              final isActive = _currentNavIndex == e.key;
              final item = e.value;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _currentNavIndex = e.key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          item['icon'] as IconData,
                          color: isActive ? AppColors.goldPrimary : AppColors.inactiveNav,
                          size: 24,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item['label'] as String,
                          style: AppTextStyles.navLabel.copyWith(
                            color: isActive ? AppColors.goldPrimary : AppColors.inactiveNav,
                          ),
                        ),
                        if (isActive)
                          Container(
                            margin: const EdgeInsets.only(top: 4),
                            width: 20,
                            height: 2,
                            decoration: BoxDecoration(
                              color: AppColors.goldPrimary,
                              borderRadius: BorderRadius.circular(1),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}



// Needed widgets referenced in home_screen
class GlowIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final Color? color;
  const GlowIconButton({super.key, required this.icon, this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.goldPrimary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: c.withOpacity(0.1),
          shape: BoxShape.circle,
          border: Border.all(color: c.withOpacity(0.3)),
        ),
        child: Icon(icon, color: c, size: 22),
      ),
    );
  }
}

class GlowCard extends StatelessWidget {
  final Widget child;
  final Color glowColor;
  final VoidCallback? onTap;
  const GlowCard({super.key, required this.child, this.glowColor = AppColors.goldPrimary, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: glowColor.withOpacity(0.3)),
          boxShadow: [BoxShadow(color: glowColor.withOpacity(0.15), blurRadius: 15)],
        ),
        child: child,
      ),
    );
  }
}
