
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models.dart';
import '../../providers/app_provider.dart';
import '../chatbot/chatbot_screen.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:intl/intl.dart';

class ArtifactDetailsScreen extends StatefulWidget {
  final Artifact artifact;
  const ArtifactDetailsScreen({super.key, required this.artifact});

  @override
  State<ArtifactDetailsScreen> createState() => _ArtifactDetailsScreenState();
}

class _ArtifactDetailsScreenState extends State<ArtifactDetailsScreen> {
  final FlutterTts flutterTts = FlutterTts();
  bool _isPlayingAudio = false;

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  void _initTts() async {
    await flutterTts.setLanguage("en-US"); // Or dynamic based on appProvider
    await flutterTts.setPitch(1.0);
    flutterTts.setCompletionHandler(() {
      if (mounted) setState(() => _isPlayingAudio = false);
    });
  }

  void _toggleAudio(String text, String langCode) async {
       if (_isPlayingAudio) {
           await flutterTts.stop();
           setState(() => _isPlayingAudio = false);
       } else {
           await flutterTts.setLanguage(langCode);
           await flutterTts.speak(text);
           setState(() => _isPlayingAudio = true);
       }
  }
  // Mock local reviews
  final List<Review> _reviews = [
      Review(id: '1', userId: 'u1', targetId: 'a1', rating: 5, comment: 'Amazing detail!', date: DateTime.now().subtract(const Duration(days: 2))),
      Review(id: '2', userId: 'u2', targetId: 'a1', rating: 4, comment: 'Very interesting history.', date: DateTime.now().subtract(const Duration(days: 5))),
  ];

  void _showQuizDialog(BuildContext context) {
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      final quiz = widget.artifact.quiz!;
      final options = appProvider.language == Language.ar ? quiz.optionsAr : quiz.optionsEn;
      
      showDialog(
          context: context,
          builder: (context) {
              return AlertDialog(
                  backgroundColor: Colors.grey[900],
                  title: Row(
                      children: [
                          Icon(Icons.quiz, color: Theme.of(context).primaryColor),
                          const SizedBox(width: 8),
                          Text(appProvider.t('quiz'), style: const TextStyle(color: Colors.white)),
                      ],
                  ),
                  content: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                          Text(quiz.question.get(appProvider.language), style: const TextStyle(color: Colors.white, fontSize: 16)),
                          const SizedBox(height: 16),
                          ...List.generate(options.length, (index) {
                              return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: ElevatedButton(
                                      onPressed: () {
                                          Navigator.pop(context); 
                                          if (index == quiz.correctIndex) {
                                              appProvider.addPoints(10);
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(content: Text(appProvider.t('correct')), backgroundColor: Colors.green)
                                              );
                                          } else {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                   SnackBar(content: Text(appProvider.t('wrong')), backgroundColor: Colors.red)
                                              );
                                          }
                                      },
                                      style: ElevatedButton.styleFrom(backgroundColor: Colors.white10, foregroundColor: Colors.white, alignment: Alignment.centerLeft),
                                      child: Text(options[index]),
                                  ),
                              );
                          })
                      ],
                  ),
              );
          }
      );
  }

  void _addReview() {
      final commentController = TextEditingController();
      double rating = 5.0;
      
      showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
              backgroundColor: Colors.grey[900],
              title: const Text("Write a Review", style: TextStyle(color: Colors.white)),
              content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                      const Text("Rate this artifact:", style: TextStyle(color: Colors.white70)),
                      const SizedBox(height: 8),
                      Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(5, (index) => IconButton(
                              onPressed: () { 
                                  // State needs to be inside StatefulBuilder for dialog update usually, simpler to just use fixed 5 for mock
                              }, 
                              icon: const Icon(Icons.star, color: Colors.amber)
                          )),
                      ),
                      TextField(
                          controller: commentController,
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(
                              hintText: "Your thoughts...",
                              hintStyle: TextStyle(color: Colors.grey),
                              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey))
                          ),
                      )
                  ],
              ),
              actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
                  ElevatedButton(
                      onPressed: () {
                          if (commentController.text.isNotEmpty) {
                              setState(() {
                                  _reviews.insert(0, Review(
                                      id: DateTime.now().toString(), 
                                      userId: 'me', 
                                      targetId: widget.artifact.id, 
                                      rating: rating, 
                                      comment: commentController.text, 
                                      date: DateTime.now()
                                  ));
                              });
                          }
                          Navigator.pop(ctx);
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).primaryColor, foregroundColor: Colors.black),
                      child: const Text("Submit"),
                  )
              ],
          )
      );
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final isFavorite = appProvider.isFavorite(widget.artifact.id);

    return Scaffold(
        body: CustomScrollView(
            slivers: [
                SliverAppBar(
                    expandedHeight: 400,
                    pinned: true,
                    leading: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white, shadows: [Shadow(color: Colors.black, blurRadius: 10)]),
                        onPressed: () => Navigator.of(context).pop(),
                    ),
                    actions: [
                        IconButton(
                            icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: Colors.red, shadows: const [Shadow(color: Colors.black, blurRadius: 10)]),
                            onPressed: () => appProvider.toggleFavorite(widget.artifact.id),
                        )
                    ],
                    flexibleSpace: FlexibleSpaceBar(
                        background: Stack(
                            fit: StackFit.expand,
                            children: [
                                Image.asset(widget.artifact.images[0], fit: BoxFit.cover),
                                const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black]))),
                                Positioned(
                                    bottom: 16, left: 16, right: 16,
                                    child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                            Text(widget.artifact.name.get(appProvider.language), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                                            const SizedBox(height: 8),
                                            Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                decoration: BoxDecoration(color: Theme.of(context).primaryColor, borderRadius: BorderRadius.circular(4)),
                                                child: Text(widget.artifact.category.name.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                            )
                                        ],
                                    ),
                                )
                            ],
                        ),
                    ),
                ),
                SliverToBoxAdapter(
                    child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                                Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                        ActionChip(
                                            avatar: Icon(_isPlayingAudio ? Icons.pause : Icons.headphones, size: 16),
                                            label: Text(_isPlayingAudio ? "Stop Audio" : "Play Audio Guide"),
                                            onPressed: () {
                                                final text = widget.artifact.description.get(appProvider.language);
                                                final lang = appProvider.language == Language.ar ? "ar" : "en-US";
                                                _toggleAudio(text, lang);
                                            },
                                        )
                                    ],
                                ),
                                const SizedBox(height: 16),
                                Text(widget.artifact.description.get(appProvider.language), style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.white70)),
                                const SizedBox(height: 24),
                                
                                if (widget.artifact.quiz != null)
                                    Container(
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(border: Border.all(color: Theme.of(context).primaryColor.withOpacity(0.5)), borderRadius: BorderRadius.circular(16)),
                                        child: Row(
                                            children: [
                                                Icon(Icons.emoji_events, color: Theme.of(context).primaryColor, size: 32),
                                                const SizedBox(width: 16),
                                                Expanded(
                                                    child: Column(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                            Text(appProvider.t('takeQuiz'), style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold, fontSize: 18)),
                                                            const Text("Earn +10 Points", style: TextStyle(color: Colors.grey, fontSize: 12)),
                                                        ],
                                                    )
                                                ),
                                                IconButton(icon: const Icon(Icons.play_arrow), onPressed: () => _showQuizDialog(context))
                                            ],
                                        ),
                                    ),

                                const SizedBox(height: 24),
                                SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChatbotScreen(artifact: widget.artifact))),
                                        icon: const Icon(Icons.chat),
                                        label: Text(appProvider.t('askAI')),
                                        style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).primaryColor, foregroundColor: Colors.black, padding: const EdgeInsets.all(16)),
                                    ),
                                ),

                                const SizedBox(height: 24),
                                Text(appProvider.t('images'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                                const SizedBox(height: 16),
                                SizedBox(
                                    height: 150,
                                    child: ListView.builder(
                                        scrollDirection: Axis.horizontal,
                                        itemCount: widget.artifact.images.length,
                                        itemBuilder: (context, index) {
                                            return Padding(
                                                padding: const EdgeInsets.only(right: 12),
                                                child: ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset(widget.artifact.images[index], width: 200, fit: BoxFit.cover)),
                                            );
                                        },
                                    ),
                                ),
                                const SizedBox(height: 32),
                                
                                // REVIEWS SECTION
                                Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                        const Text("Reviews", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                                        TextButton.icon(
                                            onPressed: _addReview, 
                                            icon: const Icon(Icons.add, size: 16),
                                            label: const Text("Write Review"),
                                            style: TextButton.styleFrom(foregroundColor: Theme.of(context).primaryColor)
                                        )
                                    ],
                                ),
                                const SizedBox(height: 16),
                                ..._reviews.map((r) => Container(
                                    margin: const EdgeInsets.only(bottom: 16),
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(12)),
                                    child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                            Row(children: [
                                                const Icon(Icons.person, size: 16, color: Colors.grey),
                                                const SizedBox(width: 8),
                                                Text("User", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                                const Spacer(),
                                                Text(DateFormat('MMM d').format(r.date), style: const TextStyle(color: Colors.grey, fontSize: 12))
                                            ]),
                                            const SizedBox(height: 8),
                                            Row(children: List.generate(5, (i) => Icon(Icons.star, size: 14, color: i < r.rating ? Colors.amber : Colors.grey))),
                                            const SizedBox(height: 8),
                                            Text(r.comment, style: const TextStyle(color: Colors.white70))
                                        ],
                                    ),
                                )).toList(),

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
