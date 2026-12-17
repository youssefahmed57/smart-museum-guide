import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../models.dart';
import '../../providers/app_provider.dart';
import '../tour/tour_chatbot_screen.dart';

class ArtifactDetailsScreen extends StatefulWidget {
  final Artifact artifact;
  final bool autoPlayAudio;

  const ArtifactDetailsScreen({
    super.key,
    required this.artifact,
    this.autoPlayAudio = false,
  });

  @override
  State<ArtifactDetailsScreen> createState() => _ArtifactDetailsScreenState();
}

class _ArtifactDetailsScreenState extends State<ArtifactDetailsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FlutterTts _flutterTts = FlutterTts();
  final AudioPlayer _audioPlayer = AudioPlayer();

  bool _isPlaying = false;
  bool _isTts = true; // Default to TTS for now

  // Scroll controller for parallax
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    
    _initAudio();

    if (widget.autoPlayAudio) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _toggleAudio();
      });
    }
  }

  Future<void> _initAudio() async {
    // Configure TTS
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);

    _flutterTts.setCompletionHandler(() {
      if (mounted) setState(() => _isPlaying = false);
    });

    _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _isPlaying = false);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _flutterTts.stop();
    _audioPlayer.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _toggleAudio() async {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final lang = appProvider.language == Language.ar ? 'ar-SA' : 'en-US';
    final text = widget.artifact.description.get(appProvider.language);

    if (_isPlaying) {
      if (_isTts) {
        await _flutterTts.stop();
      } else {
        await _audioPlayer.pause();
      }
      setState(() => _isPlaying = false);
    } else {
      setState(() => _isPlaying = true);
      if (_isTts) {
        await _flutterTts.setLanguage(lang);
        await _flutterTts.speak(text);
      } else {
        // Fallback or future MP3 support
        // await _audioPlayer.play(UrlSource('...'));
      }
    }
  }

  void _toggleFavorite(BuildContext context, AppProvider appProvider) {
    try {
      appProvider.toggleFavorite(widget.artifact.id);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final isAr = appProvider.language == Language.ar;
    bool isFav = false;
    try {
      isFav = appProvider.isFavorite(widget.artifact.id);
    } catch (_) {}

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A), // Deep dark mode
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scrollController,
            slivers: [
              _buildHeroHeader(isFav, appProvider),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 100), // Space for sticky bottom bar
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      _buildQuickInfoCards(isAr).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0, duration: 400.ms),
                      const SizedBox(height: 24),
                      _buildAudioSection(isAr).animate().fadeIn(delay: 100.ms, duration: 400.ms).slideY(begin: 0.1, end: 0, duration: 400.ms),
                      const SizedBox(height: 24),
                      _buildStoryTabs(isAr).animate().fadeIn(delay: 200.ms, duration: 400.ms).slideY(begin: 0.1, end: 0, duration: 400.ms),
                      const SizedBox(height: 32),
                      _buildSmartActions(isAr).animate().fadeIn(delay: 300.ms, duration: 400.ms).slideY(begin: 0.1, end: 0, duration: 400.ms),
                    ],
                  ),
                ),
              ),
            ],
          ),
          
          // Sticky Bottom Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildStickyBottomBar(isFav, appProvider, isAr)
              .animate().slideY(begin: 1, end: 0, duration: 500.ms, curve: Curves.easeOutExpo),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroHeader(bool isFav, AppProvider appProvider) {
    return SliverAppBar(
      expandedHeight: 400,
      pinned: true,
      stretch: true,
      backgroundColor: const Color(0xFF0D0D0D),
      elevation: 0,
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.5),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
        ),
        onPressed: () => Navigator.of(context).pop(),
      ),
      actions: [
        IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.5),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: isFav ? Colors.redAccent : Colors.white,
              size: 20,
            ),
          ),
          onPressed: () => _toggleFavorite(context, appProvider),
        ),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground, StretchMode.blurBackground],
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Parallax Image
            AnimatedBuilder(
              animation: _scrollController,
              builder: (context, child) {
                double offset = 0;
                if (_scrollController.hasClients && _scrollController.offset > 0) {
                  offset = _scrollController.offset * 0.5; // Parallax speed
                }
                return Transform.translate(
                  offset: Offset(0, offset),
                  child: child,
                );
              },
              child: _buildHeroImage(),
            ),
            // Gradient Overlay
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.3),
                    Colors.transparent,
                    const Color(0xFF0A0A0A), // Matches background
                  ],
                  stops: const [0.0, 0.4, 1.0],
                ),
              ),
            ),
            // Title
            Positioned(
              bottom: 24,
              left: 20,
              right: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.artifact.name.get(appProvider.language),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      shadows: [Shadow(color: Colors.black54, blurRadius: 10, offset: Offset(0, 4))],
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0, duration: 600.ms),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroImage() {
    if (widget.artifact.images.isEmpty) return Container(color: const Color(0xFF1A1A1A));
    final img = widget.artifact.images.first;
    if (img.startsWith('http')) {
      return Image.network(img, fit: BoxFit.cover);
    }
    return Image.asset(img, fit: BoxFit.cover);
  }

  Widget _buildQuickInfoCards(bool isAr) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: _buildInfoCard(Icons.museum_outlined, isAr ? 'الموقع' : 'Location', 'Hall A')),
          const SizedBox(width: 12),
          Expanded(child: _buildInfoCard(Icons.history_toggle_off, isAr ? 'العصر' : 'Era', '1279 BC')),
          const SizedBox(width: 12),
          Expanded(child: _buildInfoCard(Icons.category_outlined, isAr ? 'النوع' : 'Type', widget.artifact.category.name)),
        ],
      ),
    );
  }

  Widget _buildInfoCard(IconData icon, String title, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFFD4AF37), size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildAudioSection(bool isAr) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFD4AF37).withOpacity(0.15),
            const Color(0xFFB8860B).withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: _toggleAudio,
            child: Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFFD4AF37), Color(0xFFB8860B)],
                ),
                boxShadow: [
                  BoxShadow(color: Color(0x66D4AF37), blurRadius: 12, offset: Offset(0, 4)),
                ],
              ),
              child: Icon(
                _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: Colors.black,
                size: 32,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAr ? 'الدليل الصوتي' : 'Audio Guide',
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                _isPlaying ? _buildWaveform() : Text(
                  isAr ? 'اضغط للاستماع للقصة' : 'Tap to listen to the story',
                  style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13),
                ),
              ],
            ),
          ),
          // Audio source indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _isTts ? 'TTS' : 'MP3',
              style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaveform() {
    return Row(
      children: List.generate(15, (index) {
        return Container(
          margin: const EdgeInsets.only(right: 3),
          width: 3,
          height: 12.0 + (index % 3) * 4,
          decoration: BoxDecoration(
            color: const Color(0xFFD4AF37),
            borderRadius: BorderRadius.circular(2),
          ),
        ).animate(onPlay: (controller) => controller.repeat(reverse: true))
         .scaleY(begin: 0.3, end: 1.5, duration: (200 + index * 50).ms, curve: Curves.easeInOutSine);
      }),
    );
  }

  Widget _buildStoryTabs(bool isAr) {
    final appProvider = Provider.of<AppProvider>(context);
    final desc = widget.artifact.description.get(appProvider.language);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: const Color(0xFFD4AF37),
          labelColor: const Color(0xFFD4AF37),
          unselectedLabelColor: Colors.white54,
          dividerColor: Colors.transparent,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          tabs: [
            Tab(text: isAr ? 'القصة' : 'Story'),
            Tab(text: isAr ? 'الاكتشاف' : 'Discovery'),
            Tab(text: isAr ? 'الأهمية' : 'Significance'),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 180, // Fixed height for content to avoid scroll conflicts
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildStoryText(desc), // Main story
              _buildStoryText('Discovered in the late 19th century by a team of archeologists. It was found completely intact, buried deep beneath the sands.'), // Mock Discovery
              _buildStoryText('This artifact holds immense historical value, representing the pinnacle of craftsmanship during its era. It provides deep insights into ancient culture.'), // Mock Significance
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStoryText(String text) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 15,
          height: 1.8, // Elegant line height
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  Widget _buildSmartActions(bool isAr) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isAr ? 'استكشف المزيد' : 'Explore More',
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildActionBtn(
                  icon: Icons.chat_bubble_rounded,
                  label: isAr ? 'اسأل الذكاء الاصطناعي' : 'Ask AI',
                  color: const Color(0xFF4A90E2),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const TourChatbotScreen(isStandalone: true)),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionBtn(
                  icon: Icons.auto_awesome_motion_rounded,
                  label: isAr ? 'قطع مشابهة' : 'Similar Artifacts',
                  color: const Color(0xFF9B51E0),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(isAr ? 'عرض القطع المشابهة قريباً!' : 'Similar Artifacts coming soon!'),
                        backgroundColor: const Color(0xFF9B51E0),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionBtn({required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStickyBottomBar(bool isFav, AppProvider appProvider, bool isAr) {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).padding.bottom + 16,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF121212).withOpacity(0.95),
        border: const Border(top: BorderSide(color: Colors.white10)),
        boxShadow: const [
          BoxShadow(color: Colors.black54, blurRadius: 20, offset: Offset(0, -10)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Favorite
          IconButton(
            onPressed: () => _toggleFavorite(context, appProvider),
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: isFav ? Colors.redAccent : Colors.white70,
              size: 28,
            ),
          ),
          
          // Play/Pause central
          GestureDetector(
            onTap: _toggleAudio,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFD4AF37),
                borderRadius: BorderRadius.circular(30),
                boxShadow: const [BoxShadow(color: Color(0x40D4AF37), blurRadius: 10, offset: Offset(0, 4))],
              ),
              child: Row(
                children: [
                  Icon(_isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.black, size: 24),
                  const SizedBox(width: 8),
                  Text(
                    _isPlaying ? (isAr ? 'إيقاف' : 'Pause') : (isAr ? 'تشغيل' : 'Play'),
                    style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
            ),
          ),

          // Next
          IconButton(
            onPressed: () {
               ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(isAr ? 'جاري الانتقال للقطعة التالية...' : 'Navigating to next...')),
                );
            },
            icon: const Icon(
              Icons.skip_next_rounded,
              color: Colors.white70,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }
}
