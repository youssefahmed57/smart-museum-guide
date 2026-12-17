import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../mock_data.dart' as mock;
import '../../widgets/custom_button.dart';
import 'package:qr_flutter/qr_flutter.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final user = appProvider.currentUser;

    if (user == null) return const Scaffold(body: Center(child: Text("Not Logged In")));

    final favoriteArtifacts = mock.artifacts.where((art) => user.favorites.contains(art.id)).toList();
    final historyArtifacts = mock.artifacts.where((art) => user.visitHistory.contains(art.id)).toList();
    const maxPoints = 500;
    final progress = (user.points / maxPoints).clamp(0.0, 1.0);

    return Scaffold(
        appBar: AppBar(
            title: Text(appProvider.t('profile')),
            actions: [
                IconButton(
                    icon: const Icon(Icons.logout, color: Colors.red),
                    onPressed: () {
                        appProvider.logout();
                        Navigator.of(context).popUntil((r) => r.isFirst);
                        // Ideally trigger a reset to LoginScreen here if root is main.dart wrapper
                        // Assuming Provider notifies checks in main or we pushReplacement Login
                         // Quick fix:
                         Navigator.of(context).pushReplacementNamed('/'); 
                    },
                )
            ],
            backgroundColor: Colors.transparent,
            elevation: 0,
        ),
        body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
                children: [
                    // User Card
                    Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                            gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                    Theme.of(context).primaryColor.withOpacity(0.2),
                                    const Color(0xFF1a1a1a) // Museum dark
                                ]
                            ),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: Theme.of(context).primaryColor.withOpacity(0.3))
                        ),
                        child: Column(
                            children: [
                                Row(
                                    children: [
                                        CircleAvatar(
                                            radius: 32,
                                            backgroundColor: Theme.of(context).primaryColor,
                                            child: Text(user.name[0], style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black)),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                            child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                    Text(user.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                                                    Text(user.level, style: TextStyle(color: Theme.of(context).primaryColor)),
                                                ],
                                            )
                                        )
                                    ],
                                ),
                                const SizedBox(height: 24),
                                // Stats
                                Wrap( // Grid alternative
                                    spacing: 16,
                                    runSpacing: 16,
                                    children: [
                                        _buildStatCard(context, Icons.emoji_events, "${user.points}", appProvider.t('points')),
                                        _buildStatCard(context, Icons.star, "${user.favorites.length}", appProvider.t('favorites')),
                                    ],
                                ),
                                const SizedBox(height: 24),
                                // Progress
                                LinearProgressIndicator(
                                    value: progress,
                                    backgroundColor: Colors.black54,
                                    color: Theme.of(context).primaryColor,
                                ),
                                const SizedBox(height: 8),
                                Align(alignment: Alignment.centerRight, child: Text("${user.points} / $maxPoints pts", style: const TextStyle(color: Colors.grey, fontSize: 12))),
                            ],
                        ),
                    ),
                    const SizedBox(height: 32),
                    
                    // Ticket / QR Code (PRD Requirement)
                    if (user.tickets.isNotEmpty || true) ...[ // Force show for demo
                         _buildSectionHeader(context, appProvider.t('myTickets') == 'My Tickets' ? 'My Tickets' : 'تذاكري', Icons.confirmation_number),
                         Container(
                             padding: const EdgeInsets.all(16),
                             decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                             child: Column(
                                 children: [
                                     Row(
                                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                         children: [
                                             const Text("Entry Ticket", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
                                             Text(user.tickets.isNotEmpty ? user.tickets.first.date.toString().substring(0, 10) : "2025-12-14", style: const TextStyle(color: Colors.grey))
                                         ],
                                     ),
                                     const SizedBox(height: 16),
                                     Center(
                                         child: QrImageView(
                                             data: user.tickets.isNotEmpty ? user.tickets.first.id : "TICKET_123456789",
                                             version: QrVersions.auto,
                                             size: 200.0,
                                         ),
                                     ),
                                     const SizedBox(height: 8),
                                     const Text("Scan at entrance", style: TextStyle(color: Colors.grey, fontSize: 12))
                                 ],
                             ),
                         ),
                         const SizedBox(height: 32),
                    ],

                    const SizedBox(height: 32),
                    
                    // Favorites
                    _buildSectionHeader(context, appProvider.t('favorites'), Icons.favorite),
                    if (favoriteArtifacts.isEmpty) 
                        const Padding(padding: EdgeInsets.all(16), child: Text("No favorites yet", style: TextStyle(color: Colors.grey)))
                    else
                        SizedBox(
                            height: 120,
                            child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: favoriteArtifacts.length,
                                itemBuilder: (context, index) {
                                    final art = favoriteArtifacts[index];
                                    return Container(
                                        width: 100,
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
                                                child: Text(art.name.get(appProvider.language), overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 10))
                                            ),
                                        ),
                                    );
                                },
                            ),
                        ),
                    
                    const SizedBox(height: 32),
                    // History
                     _buildSectionHeader(context, appProvider.t('history'), Icons.history),
                     ListView.builder(
                         shrinkWrap: true,
                         physics: const NeverScrollableScrollPhysics(),
                         itemCount: historyArtifacts.length,
                         itemBuilder: (context, index) {
                             final art = historyArtifacts[index];
                             return ListTile(
                                 leading: ClipRRect(
                                     borderRadius: BorderRadius.circular(8),
                                     child: Image.asset(art.images[0], width: 50, height: 50, fit: BoxFit.cover),
                                 ),
                                 title: Text(art.name.get(appProvider.language), style: const TextStyle(color: Colors.white)),
                                 subtitle: Text("Visited recently", style: TextStyle(color: Colors.grey[600])),
                             );
                         },
                     )
                ],
            ),
        )
    );
  }

  Widget _buildStatCard(BuildContext context, IconData icon, String val, String label) {
      return Container(
          width: 100,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              color: Colors.white10,
              borderRadius: BorderRadius.circular(16)
          ),
          child: Column(
              children: [
                  Icon(icon, color: Theme.of(context).primaryColor),
                  const SizedBox(height: 8),
                  Text(val, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
                  Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
              ],
          ),
      );
  }

  Widget _buildSectionHeader(BuildContext context, String title, IconData icon) {
      return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
              children: [
                  Icon(icon, color: Theme.of(context).primaryColor, size: 20),
                  const SizedBox(width: 8),
                  Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ],
          ),
      );
  }
}
