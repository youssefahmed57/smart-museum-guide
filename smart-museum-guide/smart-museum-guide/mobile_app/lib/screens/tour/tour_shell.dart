import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../models.dart';
import 'tour_interactive_screen.dart';
import 'tour_chatbot_screen.dart';
import 'achievements_screen.dart';
import '../home/home_screen.dart';

class TourShell extends StatefulWidget {
  const TourShell({super.key});

  @override
  State<TourShell> createState() => _TourShellState();
}

class _TourShellState extends State<TourShell> {

  void _showEndTourDialog(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final isAr = appProvider.language == Language.ar;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: const Color(0xFFD4AF37).withOpacity(0.4),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFD4AF37).withOpacity(0.15),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Trophy icon
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFFD4AF37).withOpacity(0.3),
                      const Color(0xFFD4AF37).withOpacity(0.1),
                    ],
                  ),
                ),
                child: const Icon(
                  Icons.emoji_events,
                  color: Color(0xFFD4AF37),
                  size: 56,
                ),
              ),

              const SizedBox(height: 24),

              Text(
                isAr ? 'جولة رائعة! 🎉' : 'Tour Completed! 🎉',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                isAr
                    ? 'نأمل أنك استمتعت بجولتك في المتحف'
                    : 'Hope you enjoyed your museum tour',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 20),

              // Stats row
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem(
                      icon: Icons.visibility,
                      value: '${appProvider.visitedArtifactIds.length}',
                      label: isAr ? 'قطع' : 'Artifacts',
                    ),
                    Container(
                      width: 1,
                      height: 40,
                      color: Colors.white12,
                    ),
                    _buildStatItem(
                      icon: Icons.timer,
                      value: '25m', // Simulated
                      label: isAr ? 'دقيقة' : 'Duration',
                    ),
                    Container(
                      width: 1,
                      height: 40,
                      color: Colors.white12,
                    ),
                    _buildStatItem(
                      icon: Icons.star,
                      value: '${appProvider.visitedArtifactIds.length * 40}',
                      label: isAr ? 'نقاط' : 'Points',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Leave Review button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(isAr
                            ? 'شكراً لتقييمك!'
                            : 'Thanks for your review!'),
                        backgroundColor: const Color(0xFFD4AF37),
                      ),
                    );
                  },
                  icon: const Icon(Icons.rate_review, size: 20),
                  label: Text(
                    isAr ? 'اترك تقييم' : 'Leave Review',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD4AF37),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Exit button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    appProvider.setIsTourActive(false);
                    appProvider.setIsInMuseum(false);
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                          builder: (_) => const HomeScreen()),
                      (route) => false,
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white70,
                    side: const BorderSide(color: Colors.white24),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    isAr ? 'العودة للرئيسية' : 'Back to Home',
                    style: const TextStyle(fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFFD4AF37), size: 22),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.5),
            fontSize: 11,
          ),
        ),
      ],
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Stack(
        children: [
          const TourInteractiveScreen(),
          
          // Small Exit Button Overlay
          Positioned(
            top: 60,
            right: 20,
            child: GestureDetector(
              onTap: () => _showEndTourDialog(context),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black45,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white24),
                ),
                child: const Icon(Icons.close, color: Colors.white70, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
