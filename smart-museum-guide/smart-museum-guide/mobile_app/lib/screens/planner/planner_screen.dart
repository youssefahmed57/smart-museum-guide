
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models.dart';
import '../../providers/app_provider.dart';
import '../../services/gemini_service.dart';

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  // Options
  final List<String> governorates = ['Cairo', 'Giza', 'Luxor', 'Aswan', 'Alexandria'];
  final List<String> interests = ['Pharaonic', 'Islamic', 'Museums', 'Temples'];
  final List<String> times = ['Half Day (4h)', 'Full Day', '2 Days'];

  String? _selectedGov;
  String? _selectedTime;
  final Set<String> _selectedInterests = {};
  
  bool _isLoading = false;
  String? _plan;
  late GeminiService _geminiService;

  @override
  void initState() {
    super.initState();
    _geminiService = GeminiService();
  }

  Future<void> _generatePlan() async {
      if (_selectedGov == null || _selectedTime == null || _selectedInterests.isEmpty) return;

      setState(() {
          _isLoading = true;
          _plan = null;
      });

      try {
           final appProvider = Provider.of<AppProvider>(context, listen: false);
           final lang = appProvider.language;
           
           // Construct prompt
           final interestStr = _selectedInterests.join(", ");
           // Enhanced Prompt based on user feedback
           final prompt = lang == Language.ar
               ? "قم بإنشاء خطة زيارة سياحية منظمة في محافظة $_selectedGov لمدة $_selectedTime. الاهتمامات: $interestStr. يجب أن تتضمن الخطة أفضل الأماكن السياحية والمتاحف والقطع الأثرية التي يجب رؤيتها في هذه الأماكن لضمان أفضل استغلال للوقت. اجعلها قائمة واضحة."
               : "Create a structured tourist itinerary for $_selectedGov for $_selectedTime. Interests: $interestStr. The plan MUST include the best tourist sites, museums, and specific artifacts/pieces to see within those places to ensure the best use of time. Make it a clear list.";

           final response = await _geminiService.generateResponse(prompt, lang);
           setState(() => _plan = response);
      } catch (e) {
          setState(() => _plan = "Error: $e");
      } finally {
          setState(() => _isLoading = false);
      }
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);

    return Scaffold(
        appBar: AppBar(
            title: Text(appProvider.t('createPlan') == 'Create Plan' ? 'Create Plan' : 'خطط زيارتك'), // fallback
            backgroundColor: Colors.transparent,
            elevation: 0,
        ),
        body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                    _buildSectionTitle(context, appProvider.t('selectGovernorate') == 'Select Governorate' ? 'Select Governorate' : 'اختر المحافظة', Icons.location_city),
                    Wrap(
                        spacing: 8,
                        children: governorates.map((g) => ChoiceChip(
                            label: Text(appProvider.language == Language.ar ? _translateGov(g) : g),
                            selected: _selectedGov == g,
                            onSelected: (sel) => setState(() => _selectedGov = sel ? g : null),
                            selectedColor: Theme.of(context).primaryColor,
                            labelStyle: TextStyle(color: _selectedGov == g ? Colors.black : Colors.white),
                            backgroundColor: Colors.white10,
                        )).toList(),
                    ),
                    const SizedBox(height: 24),

                    _buildSectionTitle(context, appProvider.t('timeAvailable') == 'Time Available' ? 'Time Available' : 'الوقت المتاح', Icons.access_time),
                    Wrap(
                        spacing: 8,
                        children: times.map((t) => ChoiceChip(
                            label: Text(appProvider.language == Language.ar ? _translateTime(t) : t),
                            selected: _selectedTime == t,
                            onSelected: (sel) => setState(() => _selectedTime = sel ? t : null),
                            selectedColor: Theme.of(context).primaryColor,
                            labelStyle: TextStyle(color: _selectedTime == t ? Colors.black : Colors.white),
                            backgroundColor: Colors.white10,
                        )).toList(),
                    ),
                    const SizedBox(height: 24),

                    _buildSectionTitle(context, appProvider.t('interests') == 'Interests' ? 'Interests' : 'الاهتمامات', Icons.star),
                    Wrap(
                        spacing: 8,
                        children: interests.map((i) => FilterChip(
                            label: Text(appProvider.language == Language.ar ? _translateInterest(i) : i),
                            selected: _selectedInterests.contains(i),
                            onSelected: (sel) => setState(() {
                                if (sel) _selectedInterests.add(i);
                                else _selectedInterests.remove(i);
                            }),
                            selectedColor: Theme.of(context).primaryColor.withOpacity(0.5),
                            checkmarkColor: Theme.of(context).primaryColor,
                            labelStyle: const TextStyle(color: Colors.white),
                            backgroundColor: Colors.white10,
                        )).toList(),
                    ),
                    const SizedBox(height: 32),

                    ElevatedButton.icon(
                        onPressed: (_selectedGov != null && _selectedTime != null && _selectedInterests.isNotEmpty && !_isLoading) 
                            ? _generatePlan 
                            : null,
                        icon: _isLoading ? const SizedBox.shrink() : const Icon(Icons.auto_awesome),
                        label: _isLoading 
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                            : Text(appProvider.t('generatePlan') == 'Generate Plan' ? 'Generate Plan' : 'إنشاء الخطة'),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).primaryColor,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.all(16)
                        ),
                    ),

                    if (_plan != null) ...[
                        const SizedBox(height: 32),
                        Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                                color: Colors.white10,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Theme.of(context).primaryColor.withOpacity(0.3))
                            ),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                    Text(
                                        appProvider.t('yourPlan') == 'Your Plan' ? 'Your Plan' : 'خطتك المقترحة',
                                        style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold, fontSize: 18)
                                    ),
                                    const SizedBox(height: 16),
                                    Text(_plan!, style: const TextStyle(color: Colors.white, height: 1.5)),
                                ],
                            ),
                        )
                    ]
                ],
            ),
        )
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title, IconData icon) {
      return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
              children: [
                  Icon(icon, size: 20, color: Theme.of(context).primaryColor),
                  const SizedBox(width: 8),
                  Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ],
          ),
      );
  }

  String _translateGov(String gov) {
      switch(gov) {
          case 'Cairo': return 'القاهرة';
          case 'Giza': return 'الجيزة';
          case 'Luxor': return 'الأقصر';
          case 'Aswan': return 'أسوان';
          case 'Alexandria': return 'الإسكندرية';
          default: return gov;
      }
  }

  String _translateTime(String time) {
      if (time.contains('Half')) return 'نصف يوم (4 ساعات)';
      if (time.contains('Full')) return 'يوم كامل';
      if (time.contains('2 Days')) return 'يومين';
      return time;
  }

  String _translateInterest(String interest) {
       switch(interest) {
          case 'Pharaonic': return 'الفرعونية';
          case 'Islamic': return 'الإسلامية';
          case 'Museums': return 'المتاحف';
          case 'Temples': return 'المعابد';
          default: return interest;
       }
  }
}
