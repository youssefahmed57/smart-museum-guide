import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../auth/providers/auth_provider.dart';
import '../../booking/providers/booking_provider.dart';
import '../../settings/providers/settings_provider.dart';
import '../../../models.dart';
import '../../../shared/components/animated_navbar.dart';
import '../widgets/hero_banner_widget.dart';
import '../widgets/quick_actions_grid.dart';
import '../widgets/active_ticket_card.dart';
import '../widgets/featured_museums_list.dart';
import '../widgets/category_chips.dart';
import '../widgets/featured_artifacts_carousel.dart';
import '../widgets/daily_history_fact.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BookingProvider>().fetchMyBookings();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final bookingProvider = context.watch<BookingProvider>();
    final settingsProvider = context.watch<SettingsProvider>();
    final visitorName = authProvider.currentUser?.name ?? "زائرنا الكريم";

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.goldPrimary,
          backgroundColor: AppColors.surfaceLighter,
          onRefresh: () async {
            await context.read<BookingProvider>().fetchMyBookings();
          },
          child: CustomScrollView(
            slivers: [
              // Top Header & Search with Avatar Glow Ring
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                settingsProvider.language == Language.ar ? "مساء الخير،" : "Good Evening,",
                                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.goldPrimary),
                              ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.2),
                              Text(
                                visitorName,
                                style: AppTextStyles.h2,
                              ).animate().fadeIn(duration: 500.ms, delay: 100.ms).slideY(begin: -0.2),
                            ],
                          ),
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.notifications_none, color: AppColors.textPrimary),
                                onPressed: () {},
                              ),
                              const SizedBox(width: 8),
                              Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.goldGlow,
                                      blurRadius: 12,
                                      spreadRadius: 2,
                                    )
                                  ],
                                  border: Border.all(color: AppColors.goldPrimary, width: 2),
                                ),
                                child: CircleAvatar(
                                  radius: 24,
                                  backgroundColor: AppColors.surfaceLighter,
                                  child: Text(
                                    visitorName.isNotEmpty ? visitorName[0] : 'U', 
                                    style: const TextStyle(color: AppColors.goldPrimary, fontWeight: FontWeight.bold)
                                  ),
                                ),
                              ),
                            ],
                          ).animate().fadeIn(duration: 500.ms).slideX(begin: 0.2),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Animated Hero Banner
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.0),
                  child: HeroBannerWidget(),
                ),
              ),

              // Horizontal Category Chips
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(top: 24.0, bottom: 8.0),
                  child: CategoryChips(),
                ),
              ),

              // Dynamic Active Ticket
              if (bookingProvider.latestActiveBooking != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 24.0),
                    child: ActiveTicketCard(booking: bookingProvider.latestActiveBooking!),
                  ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2),
                ),

              // Quick Actions Grid
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(left: 20.0, right: 20.0, top: 32.0),
                  child: QuickActionsGrid(),
                ),
              ),

              // Daily History Fact Card
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(left: 20.0, right: 20.0, top: 40.0),
                  child: DailyHistoryFact(),
                ),
              ),

              // Recommended Museums Carousel
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(top: 40.0),
                  child: FeaturedMuseumsList(),
                ),
              ),

              // Featured Artifacts Carousel
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(top: 40.0, bottom: 40.0),
                  child: FeaturedArtifactsCarousel(),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: AppColors.goldPrimary,
        child: const Icon(Icons.smart_toy, color: Colors.black),
      ).animate(onPlay: (controller) => controller.repeat(reverse: true))
       .scaleXY(begin: 1.0, end: 1.05, duration: 1500.ms, curve: Curves.easeInOut),
      bottomNavigationBar: AnimatedNavbar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.museum), label: 'المتاحف'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'الحساب'),
        ],
      ),
    );
  }
}
