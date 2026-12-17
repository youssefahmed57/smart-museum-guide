import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Help & FAQ")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text("Frequently Asked Questions", style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Theme.of(context).primaryColor)),
          const SizedBox(height: 16),
          _buildFaqItem(context, "How do I scan an artifact?", "Go to the 'Scan' tab or click the scanner icon on the home screen. Point your camera at the artifact to identify it."),
          _buildFaqItem(context, "Can I book tickets online?", "Yes! Go to any museum's details page and click 'Book Ticket'."),
          _buildFaqItem(context, "Is the app free?", "The app is free to download. Some museums may require paid entry tickets."),
          _buildFaqItem(context, "How do I change the language?", "Go to Settings > Select Language."),
        ],
      ),
    );
  }

  Widget _buildFaqItem(BuildContext context, String question, String answer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: ExpansionTile(
        title: Text(question, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(answer, style: const TextStyle(color: Colors.white70)),
          )
        ],
      ),
    );
  }
}
