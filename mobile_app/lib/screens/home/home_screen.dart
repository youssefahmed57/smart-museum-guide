
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../mock_data.dart' as mock;
import '../../models.dart';
import '../museums/museum_details_screen.dart';
import '../museums/museums_list_screen.dart';
import '../planner/planner_screen.dart';
import '../profile/profile_screen.dart';
import '../scanner/scanner_screen.dart';
import 'home_search_delegate.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int currentIndex = 0;

  final List<Widget> _screens = [
     const _HomeContent(),
     const MuseumsListScreen(),
     const ScannerScreen(),
     const PlannerScreen(),
     const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: (val) => setState(() => currentIndex = val),
          selectedItemColor: const Color(0xFFD4AF37),
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.black,
          items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
              BottomNavigationBarItem(icon: Icon(Icons.museum), label: 'Museums'),
              BottomNavigationBarItem(icon: Icon(Icons.qr_code_scanner), label: 'Scan'),
              BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Plan'),
              BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          ],
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
    const _HomeContent();

    @override
    Widget build(BuildContext context) {
        final appProvider = Provider.of<AppProvider>(context);
        final featuredMuseum = mock.museums.firstWhere((m) => m.id == 'gem', orElse: () => mock.museums.first);

        return Scaffold(
            backgroundColor: Colors.black,
            body: SafeArea(
                child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                            // 1. Header (Welcome + Avatar)
                            Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                    Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                            Text(
                                                DateTime.now().hour < 12 ? (appProvider.language == Language.ar ? "صباح الخير" : "Good Morning") : (appProvider.language == Language.ar ? "مساء الخير" : "Good Evening"),
                                                style: const TextStyle(color: Colors.grey, fontSize: 14)
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                                appProvider.t('welcome'),
                                                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)
                                            ),
                                        ],
                                    ),
                                    CircleAvatar(
                                        radius: 24,
                                        backgroundColor: const Color(0xFFD4AF37),
                                        child: const Icon(Icons.person, color: Colors.black),
                                    )
                                ],
                            ),
                            
                            const SizedBox(height: 24),

                            // 2. Search Bar (Prominent)
                            GestureDetector(
                                onTap: () => showSearch(context: context, delegate: HomeSearchDelegate()),
                                child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                    decoration: BoxDecoration(
                                        color: const Color(0xFF1E1E1E),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(color: Colors.white10),
                                        boxShadow: [
                                            BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 10, offset: const Offset(0, 4))
                                        ]
                                    ),
                                    child: Row(
                                        children: [
                                            const Icon(Icons.search, color: Color(0xFFD4AF37)),
                                            const SizedBox(width: 12),
                                            Text(
                                                appProvider.language == Language.ar ? "ابحث عن متاحف أو قطع أثرية..." : "Search museums or artifacts...",
                                                style: const TextStyle(color: Colors.grey, fontSize: 14)
                                            ),
                                        ],
                                    ),
                                ),
                            ),

                            const SizedBox(height: 24),

                            // 3. Featured Section
                            Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                    Text(
                                        appProvider.language == Language.ar ? "مميز" : "Featured",
                                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)
                                    ),
                                    Text(
                                        appProvider.language == Language.ar ? "عرض الكل" : "See All",
                                        style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 12)
                                    ),
                                ],
                            ),
                            const SizedBox(height: 12),
                            GestureDetector(
                                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MuseumDetailsScreen(museum: featuredMuseum))),
                                child: Container(
                                    height: 200,
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(20),
                                        image: DecorationImage(
                                            image: AssetImage(featuredMuseum.imageUrl),
                                            fit: BoxFit.cover,
                                        )
                                    ),
                                    child: Container(
                                        decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(20),
                                            gradient: LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [Colors.transparent, Colors.black.withOpacity(0.9)]
                                            )
                                        ),
                                        padding: const EdgeInsets.all(16),
                                        alignment: Alignment.bottomRight,
                                        child: Column(
                                            mainAxisAlignment: MainAxisAlignment.end,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                                Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                    decoration: BoxDecoration(color: const Color(0xFFD4AF37), borderRadius: BorderRadius.circular(8)),
                                                    child: Text(appProvider.language == Language.ar ? " الأكثر زيارة" : "Top Visited", style: const TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold))
                                                ),
                                                const SizedBox(height: 8),
                                                Text(featuredMuseum.name.get(appProvider.language), style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                                                Text(featuredMuseum.location.address.get(appProvider.language), style: const TextStyle(color: Colors.white70, fontSize: 12))
                                            ],
                                        ),
                                    ),
                                ),
                            ),

                            const SizedBox(height: 24),

                            // 4. Categories (Eras)
                            Text(
                                appProvider.t('categories'),
                                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                                height: 110,
                                child: ListView(
                                    scrollDirection: Axis.horizontal,
                                    children: [
                                        _EraItem(titleEn: "Pharaonic", titleAr: "الفرعونية", image: 'assets/images/museum_gem.png'),
                                        _EraItem(titleEn: "Islamic", titleAr: "الإسلامية", image: 'assets/images/museum_luxor.png'), // Need placeholder or icon
                                        _EraItem(titleEn: "Roman", titleAr: "الرومانية", image: 'assets/images/museum_gem.png'),
                                        _EraItem(titleEn: "Coptic", titleAr: "القبطية", image: 'assets/images/museum_luxor.png'),
                                    ],
                                ),
                            ),

                             // 5. AI Assistant Banner
                             const SizedBox(height: 20),
                             Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                    color: const Color(0xFFD4AF37).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.3))
                                ),
                                child: Row(
                                    children: [
                                        const Icon(Icons.psychology, color: Color(0xFFD4AF37), size: 32),
                                        const SizedBox(width: 16),
                                        Expanded(
                                            child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                    Text(appProvider.language == Language.ar ? "اسأل المرشد الذكي" : "Ask Smart Guide", style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
                                                    Text(appProvider.language == Language.ar ? "احصل على خطة زيارة مخصصة" : "Get a personalized visit plan", style: const TextStyle(color: Colors.white70, fontSize: 12)),
                                                ],
                                            )
                                        ),
                                        const Icon(Icons.arrow_forward_ios, color: Color(0xFFD4AF37), size: 16)
                                    ],
                                ),
                             ),

                             const SizedBox(height: 40), // Bottom padding
                        ],
                    ),
                ),
            ),
        );
    }
}

class _EraItem extends StatelessWidget {
    final String titleEn;
    final String titleAr;
    final String image;

    const _EraItem({required this.titleEn, required this.titleAr, required this.image});

    @override
    Widget build(BuildContext context) {
        final appProvider = Provider.of<AppProvider>(context);
        return Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Column(
                children: [
                     Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFFD4AF37), width: 2),
                            image: DecorationImage(image: AssetImage(image), fit: BoxFit.cover)
                        ),
                     ),
                     const SizedBox(height: 8),
                     Text(
                        appProvider.language == Language.ar ? titleAr : titleEn,
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500)
                     )
                ],
            ),
        );
    }
}
