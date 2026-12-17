
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models.dart';
import '../../providers/app_provider.dart';
import '../../mock_data.dart' as mock;
import '../artifacts/artifact_details_screen.dart';
import '../booking/booking_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class MuseumDetailsScreen extends StatelessWidget {
  final Museum museum;

  const MuseumDetailsScreen({super.key, required this.museum});
  
  bool _isOpen(String hours) {
      // Very robust parsing logic omitted, implementing basic check or assumption
      // Assuming hours is "09:00 AM - 05:00 PM"
      // Check if current hour is within range.
      final now = DateTime.now();
      final hour = now.hour; // 0-23
      // Parse start/end approximated
      // Simple mock: Open between 9 and 17
      return hour >= 9 && hour < 17;
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final isOpen = _isOpen(museum.openingHours);
    
    // Find highlights (artifacts belonging to this museum)
    final highlights = mock.artifacts.where((a) => a.museumId == museum.id).take(5).toList();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(museum.name.get(appProvider.language), style: const TextStyle(color: Colors.white, shadows: [Shadow(color: Colors.black, blurRadius: 10)])),
              background: Image.asset(
                museum.imageUrl,
                fit: BoxFit.cover,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header: Status, Rating, Map
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                          Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                  color: isOpen ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: isOpen ? Colors.green : Colors.red)
                              ),
                              child: Text(
                                  isOpen ? (appProvider.t('openNow') == 'Open Now' ? 'Open Now' : 'مفتوح الآن') : "Closed",
                                  style: TextStyle(color: isOpen ? Colors.green : Colors.red, fontWeight: FontWeight.bold)
                              ),
                          ),
                          Row(
                              children: [
                                  const Icon(Icons.star, color: Colors.orange, size: 20),
                                  Text(" ${museum.rating}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16))
                              ],
                          )
                      ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Location Button
                  OutlinedButton.icon(
                      onPressed: () {
                          launchUrl(Uri.parse(museum.location.googleMapUrl));
                      },
                      icon: const Icon(Icons.map, color: Color(0xFFD4AF37)),
                      label: Text(
                          appProvider.t('location') == 'Location' ? 'View on Map' : 'عرض على الخريطة',
                          style: const TextStyle(color: Colors.white)
                      ),
                      style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFD4AF37)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                      ),
                  ),

                  const SizedBox(height: 24),
                  
                  // Prices
                   Text(
                    appProvider.t('ticketPrice'),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: const Color(0xFFD4AF37)),
                  ),
                  const SizedBox(height: 12),
                  Row(
                      children: [
                          Expanded(child: _PriceCard(title: appProvider.t('adult'), price: "${museum.price.adult}", currency: museum.price.currency.get(appProvider.language))),
                          const SizedBox(width: 12),
                          Expanded(child: _PriceCard(title: appProvider.t('student'), price: "${museum.price.student}", currency: museum.price.currency.get(appProvider.language))),
                      ],
                  ),

                  const SizedBox(height: 24),
                  // About
                  Text(
                    appProvider.t('about') == 'About' ? 'About' : 'نبذة',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: const Color(0xFFD4AF37)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    museum.description.get(appProvider.language),
                    style: const TextStyle(color: Colors.white70, height: 1.5, fontSize: 16),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Highlights
                  if (highlights.isNotEmpty) ...[
                       Text(
                        appProvider.t('highlights'),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: const Color(0xFFD4AF37)),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                          height: 140,
                          child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: highlights.length,
                              itemBuilder: (context, index) {
                                  final art = highlights[index];
                                  return GestureDetector(
                                      onTap: () {
                                          Navigator.of(context).push(
                                              MaterialPageRoute(builder: (_) => ArtifactDetailsScreen(artifact: art))
                                          );
                                      },
                                      child: Container(
                                          width: 120,
                                          margin: const EdgeInsets.only(right: 12),
                                          decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(12),
                                              image: DecorationImage(image: NetworkImage(art.images[0]), fit: BoxFit.cover)
                                          ),
                                          child: Align(
                                              alignment: Alignment.bottomCenter,
                                              child: Container(
                                                  color: Colors.black54,
                                                  width: double.infinity,
                                                  padding: const EdgeInsets.all(4),
                                                  child: Text(
                                                      art.name.get(appProvider.language),
                                                      maxLines: 2,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: const TextStyle(color: Colors.white, fontSize: 11),
                                                      textAlign: TextAlign.center,
                                                  )
                                              ),
                                          ),
                                      ),
                                  );
                              },
                          ),
                      ),
                      const SizedBox(height: 24),
                  ],

                  // Amenities
                  Text(
                    appProvider.t('amenities'),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: const Color(0xFFD4AF37)),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                      spacing: 16,
                      children: museum.features.map((f) => _AmenityIcon(feature: f)).toList(),
                  ),

                  const SizedBox(height: 32),
                  SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                          onPressed: () {
                              Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => BookingScreen(museum: museum))
                              );
                          },
                          style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFD4AF37),
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.all(16),
                              textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
                          ),
                          child: Text(appProvider.t('bookNow')),
                      )
                  ),

                  const SizedBox(height: 32),
                  const Divider(color: Colors.white24),
                  const SizedBox(height: 16),

                  // Reviews Legend
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Reviews (128)", style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Theme.of(context).primaryColor)),
                      TextButton.icon(
                        onPressed: () {
                          // Show Add Review Dialog
                          showDialog(context: context, builder: (_) => AlertDialog(
                            backgroundColor: const Color(0xFF2A2A2A),
                            title: const Text("Write a Review", style: TextStyle(color: Colors.white)),
                            content: const TextField(
                              decoration: InputDecoration(
                                hintText: "Share your experience...",
                                hintStyle: TextStyle(color: Colors.white54),
                                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
                              ),
                              style: TextStyle(color: Colors.white),
                              maxLines: 3,
                            ),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
                              ElevatedButton(onPressed: () {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Review submitted!")));
                              }, child: const Text("Submit")),
                            ],
                          ));
                        },
                        icon: const Icon(Icons.rate_review, size: 18),
                        label: const Text("Write Review"),
                      )
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Mock Review 1
                  _buildReviewItem(context, "Sarah Jenkins", "Amazing architecture! The collection is vast.", 5),
                  // Mock Review 2
                  _buildReviewItem(context, "Ahmed Ali", "جميل جدا ولكن يحتاج الى تنظيم اكثر في الدخول.", 4),
                  // Mock Review 3
                  _buildReviewItem(context, "John Doe", "A must visit place in Cairo.", 5),
                  
                  const SizedBox(height: 50),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}

class _PriceCard extends StatelessWidget {
    final String title, price, currency;
    const _PriceCard({required this.title, required this.price, required this.currency});

    @override
    Widget build(BuildContext context) {
        return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white24)
            ),
            child: Column(
                children: [
                    Text(title, style: const TextStyle(color: Colors.grey)),
                    const SizedBox(height: 4),
                    Text("$price $currency", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18))
                ],
            ),
        );
    }
}

class _AmenityIcon extends StatelessWidget {
    final String feature;
    const _AmenityIcon({required this.feature});

    @override
    Widget build(BuildContext context) {
        IconData icon;
        switch(feature) {
            case 'wifi': icon = Icons.wifi; break;
            case 'cafe': icon = Icons.local_cafe; break;
            case 'parking': icon = Icons.local_parking; break;
            case 'audioGuide': icon = Icons.headset; break;
            default: icon = Icons.check_circle;
        }
        
        return Column(
            children: [
                CircleAvatar(backgroundColor: Colors.white10, child: Icon(icon, color: Colors.white)),
                const SizedBox(height: 4),
                // Text(feature, style: const TextStyle(color: Colors.grey, fontSize: 10))
            ],
        );
    }
}
