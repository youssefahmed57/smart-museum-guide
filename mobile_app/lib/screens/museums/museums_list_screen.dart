
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models.dart';
import '../../providers/app_provider.dart';
import '../home/home_search_delegate.dart';
import '../../mock_data.dart' as mock;
import 'museum_details_screen.dart';

class MuseumsListScreen extends StatefulWidget {
  const MuseumsListScreen({super.key});

  @override
  State<MuseumsListScreen> createState() => _MuseumsListScreenState();
}

class _MuseumsListScreenState extends State<MuseumsListScreen> {
  String _selectedGov = 'All';
  final List<String> governorates = ['All', 'Cairo', 'Giza', 'Luxor', 'Aswan', 'Alexandria'];

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    
    final filteredMuseums = _selectedGov == 'All' 
        ? mock.museums 
        : mock.museums.where((m) => m.region == _selectedGov).toList();

    return Scaffold(
        appBar: AppBar(
            title: Text(appProvider.t('museums')),
            backgroundColor: Colors.transparent, 
            foregroundColor: const Color(0xFFD4AF37),
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.search),
                onPressed: () => showSearch(context: context, delegate: HomeSearchDelegate()),
              )
            ],
        ),
        body: Column(
            children: [
                // Filter Tabs
                SizedBox(
                    height: 50,
                    child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        scrollDirection: Axis.horizontal,
                        itemCount: governorates.length,
                        separatorBuilder: (_,__) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                            final gov = governorates[index];
                            final isSelected = _selectedGov == gov;
                            return ChoiceChip(
                                label: Text(gov),
                                selected: isSelected,
                                onSelected: (sel) => setState(() => _selectedGov = gov),
                                selectedColor: Theme.of(context).primaryColor,
                                labelStyle: TextStyle(color: isSelected ? Colors.black : Colors.white),
                                backgroundColor: Colors.white10,
                            );
                        },
                    ),
                ),
                const SizedBox(height: 8),
                Expanded(
                    child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredMuseums.length,
                        itemBuilder: (context, index) {
                            final museum = filteredMuseums[index];
                            return Card(
                                margin: const EdgeInsets.only(bottom: 16),
                                clipBehavior: Clip.antiAlias,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                child: InkWell(
                                    onTap: () {
                                        Navigator.of(context).push(
                                            MaterialPageRoute(builder: (_) => MuseumDetailsScreen(museum: museum))
                                        );
                                    },
                                    child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.stretch,
                                        children: [
                                            Stack(
                                                children: [
                                                    Image.asset(
                                                        museum.imageUrl,
                                                        height: 120,
                                                        width: 120,
                                                        fit: BoxFit.cover,
                                                    ),
                                                    Positioned(
                                                        top: 12, right: 12,
                                                        child: Container(
                                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                            decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12)),
                                                            child: Row(
                                                                children: [
                                                                    const Icon(Icons.star, color: Colors.amber, size: 14),
                                                                    const SizedBox(width: 4),
                                                                    Text("${museum.rating}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                                                ],
                                                            ),
                                                        ),
                                                    )
                                                ],
                                            ),
                                            Padding(
                                                padding: const EdgeInsets.all(16),
                                                child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                        Text(museum.name.get(appProvider.language), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                                        const SizedBox(height: 4),
                                                        Text(museum.location.address.get(appProvider.language), style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                                        const SizedBox(height: 12),
                                                        Row(
                                                            children: [
                                                                Icon(Icons.access_time, size: 14, color: Theme.of(context).primaryColor),
                                                                const SizedBox(width: 4),
                                                                Text(museum.openingHours, style: const TextStyle(fontSize: 12)),
                                                                const Spacer(),
                                                                Text(appProvider.t('viewDetails') == 'View Details' ? 'View Details' : 'عرض التفاصيل', style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold, fontSize: 12)),
                                                            ],
                                                        )
                                                    ],
                                                ),
                                            )
                                        ],
                                    ),
                                ),
                            );
                        },
                    ),
                )
            ],
        )
    );
  }
}
