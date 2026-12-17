import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/app_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/skeleton_loader.dart';
import '../../models.dart';

class MuseumsListScreen extends StatefulWidget {
  const MuseumsListScreen({super.key});

  @override
  State<MuseumsListScreen> createState() => _MuseumsListScreenState();
}

class _MuseumsListScreenState extends State<MuseumsListScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'الكل';
  bool _isGridView = false;

  final List<String> _categories = ['الكل', 'فرعوني', 'إسلامي', 'روماني', 'قبطي'];

  List<Museum> _filterMuseums(List<Museum> museums) {
    return museums.where((m) {
      final matchesSearch = _searchQuery.isEmpty ||
          m.name.ar.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          m.description.ar.contains(_searchQuery);
      return matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: Consumer<AppProvider>(
        builder: (context, provider, _) {
          final filtered = _filterMuseums(provider.museums);
          return CustomScrollView(
            slivers: [
              _buildAppBar(),
              SliverToBoxAdapter(child: _buildSearchBar()),
              SliverToBoxAdapter(child: _buildCategoryFilter()),
              SliverToBoxAdapter(child: _buildViewToggle(filtered.length)),
              if (provider.isLoading)
                const SliverToBoxAdapter(child: _LoadingGrid())
              else if (filtered.isEmpty)
                SliverToBoxAdapter(child: _buildEmpty())
              else if (_isGridView)
                _buildGridView(filtered)
              else
                _buildListView(filtered),
              const SliverToBoxAdapter(child: SizedBox(height: 30)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      pinned: true,
      backgroundColor: AppColors.bgPrimary,
      expandedHeight: 120,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        title: Text('المتاحف', style: AppTextStyles.headlineLarge),
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.bgPrimary, AppColors.bgSecondary],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: TextField(
        onChanged: (v) => setState(() => _searchQuery = v),
        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: 'ابحث عن متحف...',
          prefixIcon: const Icon(Icons.search, color: AppColors.iconDefault, size: 20),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: AppColors.iconDefault, size: 18),
                  onPressed: () => setState(() => _searchQuery = ''),
                )
              : null,
        ),
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildCategoryFilter() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final isSelected = _selectedCategory == cat;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: isSelected ? AppColors.goldGradient : null,
                color: isSelected ? null : AppColors.bgSurface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? AppColors.goldPrimary : AppColors.divider,
                ),
              ),
              child: Text(
                cat,
                style: AppTextStyles.labelSmall.copyWith(
                  color: isSelected ? AppColors.bgPrimary : AppColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    ).animate().fadeIn(delay: 300.ms);
  }

  Widget _buildViewToggle(int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          Text(
            '$count متحف',
            style: AppTextStyles.bodySmall,
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => setState(() => _isGridView = !_isGridView),
            child: Icon(
              _isGridView ? Icons.view_list_rounded : Icons.grid_view_rounded,
              color: AppColors.goldPrimary,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListView(List<Museum> museums) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) => _buildListCard(museums[index])
            .animate()
            .fadeIn(delay: Duration(milliseconds: index * 80))
            .slideX(begin: 0.1, end: 0),
        childCount: museums.length,
      ),
    );
  }

  Widget _buildGridView(List<Museum> museums) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate(
          (context, index) => _buildGridCard(museums[index])
              .animate()
              .fadeIn(delay: Duration(milliseconds: index * 60))
              .scale(begin: const Offset(0.9, 0.9), end: const Offset(1, 1)),
          childCount: museums.length,
        ),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.8,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
      ),
    );
  }

  Widget _buildListCard(Museum museum) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pushNamed('/museum-details', arguments: museum.id),
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 14),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.divider, width: 0.5),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(right: Radius.circular(20)),
              child: SizedBox(
                width: 110,
                height: 110,
                child: museum.imageUrl.startsWith('http')
                    ? CachedNetworkImage(
                        imageUrl: museum.imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(color: AppColors.bgSurface),
                        errorWidget: (_, __, ___) => _museumIconPlaceholder(),
                      )
                    : _museumIconPlaceholder(),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(museum.name.ar, style: AppTextStyles.labelLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(museum.description.ar, style: AppTextStyles.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, color: AppColors.goldPrimary, size: 14),
                        const SizedBox(width: 3),
                        Text(museum.rating.toStringAsFixed(1), style: AppTextStyles.labelSmall.copyWith(color: AppColors.goldPrimary)),
                        const SizedBox(width: 10),
                        const Icon(Icons.monetization_on_outlined, color: AppColors.textHint, size: 13),
                        const SizedBox(width: 3),
                        Text('${museum.price.adult.toInt()} ج.م', style: AppTextStyles.captionText),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(left: 12),
              child: Icon(Icons.arrow_back_ios_rounded, color: AppColors.goldPrimary, size: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridCard(Museum museum) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pushNamed('/museum-details', arguments: museum.id),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: AppColors.bgCard,
          border: Border.all(color: AppColors.divider, width: 0.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  museum.imageUrl.startsWith('http')
                      ? CachedNetworkImage(
                          imageUrl: museum.imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(color: AppColors.bgSurface),
                          errorWidget: (_, __, ___) => _museumIconPlaceholder(),
                        )
                      : _museumIconPlaceholder(),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.goldPrimary.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.star_rounded, color: Colors.white, size: 11),
                          const SizedBox(width: 3),
                          Text(museum.rating.toStringAsFixed(1), style: AppTextStyles.badgeText),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(museum.name.ar, style: AppTextStyles.labelMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text('${museum.price.adult.toInt()} ج.م', style: AppTextStyles.captionText.copyWith(color: AppColors.goldPrimary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _museumIconPlaceholder() {
    return Container(
      color: AppColors.bgSurface,
      child: const Center(child: Text('🏛️', style: TextStyle(fontSize: 36))),
    );
  }

  Widget _buildEmpty() {
    return Padding(
      padding: const EdgeInsets.all(60),
      child: Column(
        children: [
          const Text('🔍', style: TextStyle(fontSize: 60)),
          const SizedBox(height: 16),
          Text('لا توجد نتائج', style: AppTextStyles.headlineSmall),
          const SizedBox(height: 8),
          Text('جرب بحثاً مختلفاً', style: AppTextStyles.bodyMedium),
        ],
      ),
    );
  }
}

class _LoadingGrid extends StatelessWidget {
  const _LoadingGrid();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: List.generate(3, (_) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: const SkeletonLoader(height: 110, borderRadius: 20),
        )),
      ),
    );
  }
}
