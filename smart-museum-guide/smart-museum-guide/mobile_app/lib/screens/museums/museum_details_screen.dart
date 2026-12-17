import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/app_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/glass_container.dart';
import '../../shared/widgets/glow_button.dart';
import '../../models.dart';

class MuseumDetailsScreen extends StatefulWidget {
  final String museumId;
  const MuseumDetailsScreen({super.key, required this.museumId});

  @override
  State<MuseumDetailsScreen> createState() => _MuseumDetailsScreenState();
}

class _MuseumDetailsScreenState extends State<MuseumDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Museum? _museum;
  bool _isLoading = true;

  final List<Map<String, dynamic>> _services = [
    {'icon': Icons.wifi, 'label': 'واي فاي مجاني'},
    {'icon': Icons.local_cafe, 'label': 'كافيتيريا'},
    {'icon': Icons.headset, 'label': 'إرشاد صوتي'},
    {'icon': Icons.accessible, 'label': 'إمكانية الوصول'},
    {'icon': Icons.local_parking, 'label': 'موقف سيارات'},
    {'icon': Icons.camera_alt, 'label': 'تصوير مسموح'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadMuseum();
  }

  Future<void> _loadMuseum() async {
    final provider = Provider.of<AppProvider>(context, listen: false);
    // Try from cache first
    Museum? museum = provider.museums.firstWhere(
      (m) => m.id == widget.museumId,
      orElse: () => provider.museums.isNotEmpty ? provider.museums.first : throw Exception('not found'),
    );
    if (mounted) {
      setState(() { _museum = museum; _isLoading = false; });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.bgPrimary,
        body: Center(child: CircularProgressIndicator(color: AppColors.goldPrimary)),
      );
    }

    if (_museum == null) {
      return Scaffold(
        backgroundColor: AppColors.bgPrimary,
        appBar: AppBar(title: const Text('المتحف')),
        body: Center(child: Text('لم يُعثر على المتحف', style: AppTextStyles.bodyLarge)),
      );
    }

    final museum = _museum!;
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(museum),
          SliverToBoxAdapter(child: _buildInfo(museum)),
          SliverToBoxAdapter(child: _buildTabs()),
          SliverToBoxAdapter(child: _buildTabContent(museum)),
          SliverToBoxAdapter(child: _buildBookingButtons(museum)),
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(Museum museum) {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      backgroundColor: AppColors.bgPrimary,
      leading: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.glassDark,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            museum.imageUrl.startsWith('http')
                ? CachedNetworkImage(
                    imageUrl: museum.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(color: AppColors.bgSurface),
                    errorWidget: (_, __, ___) => Container(
                      color: AppColors.bgSurface,
                      child: const Center(child: Text('🏛️', style: TextStyle(fontSize: 80))),
                    ),
                  )
                : Container(
                    color: AppColors.bgSurface,
                    child: const Center(child: Text('🏛️', style: TextStyle(fontSize: 80))),
                  ),
            // Gradient overlay
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, AppColors.bgPrimary],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.4, 1.0],
                ),
              ),
            ),
            // Rating badge
            Positioned(
              bottom: 20,
              right: 20,
              child: GoldGlassContainer(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star_rounded, color: AppColors.goldPrimary, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      museum.rating.toStringAsFixed(1),
                      style: AppTextStyles.labelMedium.copyWith(color: AppColors.goldPrimary),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfo(Museum museum) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(museum.name.ar, style: AppTextStyles.displaySmall)
              .animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
          const SizedBox(height: 12),
          Row(
            children: [
              _infoChip(Icons.location_on_outlined, museum.location.address.ar.isNotEmpty ? museum.location.address.ar : 'مصر'),
              const SizedBox(width: 10),
              _infoChip(Icons.access_time_rounded, museum.openingHours),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _priceBox('البالغين', '${museum.price.adult.toInt()} ج.م'),
              const SizedBox(width: 10),
              _priceBox('الطلاب', '${museum.price.student.toInt()} ج.م'),
              const SizedBox(width: 10),
              _priceBox('الأجانب', '${(museum.price.adult * 2).toInt()} ج.م'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.goldPrimary, size: 14),
          const SizedBox(width: 5),
          Text(text, style: AppTextStyles.captionText, maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _priceBox(String label, String price) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.bgSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          children: [
            Text(price, style: AppTextStyles.labelMedium.copyWith(color: AppColors.goldPrimary)),
            const SizedBox(height: 2),
            Text(label, style: AppTextStyles.captionText),
          ],
        ),
      ),
    );
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: TabBar(
        controller: _tabController,
        labelColor: AppColors.goldPrimary,
        unselectedLabelColor: AppColors.textHint,
        indicatorColor: AppColors.goldPrimary,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: AppColors.divider,
        tabs: const [
          Tab(text: 'عن المتحف'),
          Tab(text: 'الخدمات'),
          Tab(text: 'التقييمات'),
        ],
      ),
    );
  }

  Widget _buildTabContent(Museum museum) {
    return SizedBox(
      height: 280,
      child: TabBarView(
        controller: _tabController,
        children: [
          _buildAboutTab(museum),
          _buildServicesTab(),
          _buildReviewsTab(),
        ],
      ),
    );
  }

  Widget _buildAboutTab(Museum museum) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Text(
        museum.description.ar.isNotEmpty
            ? museum.description.ar
            : 'متحف مصري رائع يضم مجموعة نادرة من القطع الأثرية والتحف التاريخية التي تروي قصة الحضارة المصرية العريقة عبر آلاف السنين.',
        style: AppTextStyles.bodyMedium.copyWith(height: 1.9),
      ),
    );
  }

  Widget _buildServicesTab() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 1.1,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: _services.length,
        itemBuilder: (context, index) {
          final s = _services[index];
          return Container(
            decoration: BoxDecoration(
              color: AppColors.bgSurface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.divider),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(s['icon'] as IconData, color: AppColors.goldPrimary, size: 24),
                const SizedBox(height: 6),
                Text(s['label'] as String, style: AppTextStyles.captionText, textAlign: TextAlign.center),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildReviewsTab() {
    final reviews = [
      {'name': 'أحمد محمد', 'rating': 5, 'comment': 'تجربة رائعة ومذهلة! المكان فخم والقطع الأثرية مدهشة'},
      {'name': 'فاطمة علي', 'rating': 4, 'comment': 'متحف ممتاز ويستحق الزيارة. الإرشاد الصوتي مفيد جداً'},
      {'name': 'محمود السيد', 'rating': 5, 'comment': 'أفضل متحف زرته في حياتي. سأعود مرة أخرى!'},
    ];

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      itemCount: reviews.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final r = reviews[index];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.bgSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(r['name'] as String, style: AppTextStyles.labelMedium),
                  const Spacer(),
                  ...List.generate(r['rating'] as int, (_) => const Icon(Icons.star_rounded, color: AppColors.goldPrimary, size: 14)),
                ],
              ),
              const SizedBox(height: 6),
              Text(r['comment'] as String, style: AppTextStyles.bodySmall),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBookingButtons(Museum museum) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        children: [
          GlowButton(
            text: 'احجز تذكرة الآن',
            icon: const Icon(Icons.calendar_today_rounded, color: AppColors.bgPrimary, size: 18),
            onTap: () => Navigator.of(context).pushNamed('/booking', arguments: museum.id),
          ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.3, end: 0),
          const SizedBox(height: 12),
          GlowButton(
            text: 'ابدأ جولة افتراضية',
            isOutlined: true,
            icon: const Icon(Icons.play_circle_outline_rounded, color: AppColors.goldPrimary, size: 18),
            onTap: () {
              Navigator.of(context).pushNamed('/tour-started', arguments: {
                'museumId': museum.id,
                'museumName': museum.name.ar,
              });
            },
          ).animate().fadeIn(delay: 500.ms),
        ],
      ),
    );
  }
}