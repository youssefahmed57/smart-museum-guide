import 'package:flutter/material.dart';
import '../../models.dart';
import '../museums/museum_details_screen.dart';
import '../artifacts/artifact_details_screen.dart';
import '../../providers/app_provider.dart';
import 'package:provider/provider.dart';

class HomeSearchDelegate extends SearchDelegate {
  
  @override
  ThemeData appBarTheme(BuildContext context) {
    return Theme.of(context).copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.black,
        foregroundColor: Color(0xFFD4AF37),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        hintStyle: TextStyle(color: Colors.grey),
        border: InputBorder.none,
      ),
      textTheme: const TextTheme(
        titleLarge: TextStyle(color: Colors.white, fontSize: 18),
      ),
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSearchResults(context);
  }

  Widget _buildSearchResults(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final queryLower = query.toLowerCase();

    // Filter Museums
    final museums = appProvider.museums.where((m) {
      final nameAr = m.name.ar.toLowerCase();
      final nameEn = m.name.en.toLowerCase();
      return nameAr.contains(queryLower) || nameEn.contains(queryLower);
    }).toList();

    // Filter Artifacts
    final artifacts = appProvider.artifacts.where((a) {
      final nameAr = a.name.ar.toLowerCase();
      final nameEn = a.name.en.toLowerCase();
      return nameAr.contains(queryLower) || nameEn.contains(queryLower);
    }).toList();

    if (query.isEmpty) {
      return Container(
        color: const Color(0xFF1A1A1A),
        child: const Center(
          child: Text("Search for Museums or Artifacts...", style: TextStyle(color: Colors.grey)),
        ),
      );
    }

    if (museums.isEmpty && artifacts.isEmpty) {
       return Container(
        color: const Color(0xFF1A1A1A),
        child: const Center(
          child: Text("No results found.", style: TextStyle(color: Colors.grey)),
        ),
      );
    }

    return Container(
      color: const Color(0xFF1A1A1A),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (museums.isNotEmpty) ...[
            Text("Museums", style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 8),
            ...museums.map((m) => ListTile(
              leading: Image(image: m.imageProvider, width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => Image.asset('assets/images/museum_gem.png', width: 50, height: 50, fit: BoxFit.cover)),
              title: Text(m.name.get(appProvider.language), style: const TextStyle(color: Colors.white)),
              subtitle: Text(m.region.name, style: const TextStyle(color: Colors.grey)),
              onTap: () {
                close(context, null);
                Navigator.push(context, MaterialPageRoute(builder: (_) => MuseumDetailsScreen(museum: m)));
              },
            )),
            const SizedBox(height: 16),
          ],
          if (artifacts.isNotEmpty) ...[
            Text("Artifacts", style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 8),
             ...artifacts.map((a) => ListTile(
              leading: Image(image: a.imageProvider, width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => Image.asset('assets/images/museum_gem.png', width: 50, height: 50, fit: BoxFit.cover)),
              title: Text(a.name.get(appProvider.language), style: const TextStyle(color: Colors.white)),
               subtitle: Text("Artifact", style: const TextStyle(color: Colors.grey)),
              onTap: () {
                close(context, null);
                Navigator.push(context, MaterialPageRoute(builder: (_) => ArtifactDetailsScreen(artifact: a)));
              },
            )),
          ]
        ],
      ),
    );
  }
}
