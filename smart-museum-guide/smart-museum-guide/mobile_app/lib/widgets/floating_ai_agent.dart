
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../services/gemini_service.dart';
import '../models.dart';

class FloatingAIAgent extends StatefulWidget {
  const FloatingAIAgent({super.key});

  @override
  State<FloatingAIAgent> createState() => _FloatingAIAgentState();
}

class _FloatingAIAgentState extends State<FloatingAIAgent> {
  bool _isOpen = false;
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, dynamic>> _messages = []; // {text, isUser}
  bool _isLoading = false;
  late GeminiService _geminiService;
  
  // Offset for dragging
  Offset _offset = const Offset(20, 100); // Bottom-rightish or relative to corner

  @override
  void initState() {
    super.initState();
    _geminiService = GeminiService();
  }

  void _sendMessage() async {
      if (_controller.text.trim().isEmpty) return;
      final text = _controller.text;
      
      setState(() {
          _messages.add({"text": text, "isUser": true});
          _isLoading = true;
          _controller.clear();
      });

      try {
          final appProvider = Provider.of<AppProvider>(context, listen: false);
          final response = await _geminiService.generateResponse(text, appProvider.language);
          if (mounted) {
              setState(() {
                  _messages.add({"text": response, "isUser": false});
              });
          }
      } catch (e) {
          if (mounted) {
              setState(() {
                 _messages.add({"text": "Error: $e", "isUser": false});
              });
          }
      } finally {
          if (mounted) setState(() => _isLoading = false);
      }
  }

  @override
  Widget build(BuildContext context) {
    if (_isOpen) {
        // Full chat window (or dialog style)
        // We can make it draggable or just fixed center/bottom
        // For "floating" feel, let's make it a positioned card
        return Stack(
            children: [
                // Dimmed background to close
                Positioned.fill(
                    child: GestureDetector(
                        onTap: () => setState(() => _isOpen = false),
                        child: Container(color: Colors.black26),
                    )
                ),
                Positioned(
                    bottom: 100,
                    right: 20,
                    left: 20, // Responsive width
                    child: Material(
                        color: Colors.transparent,
                        child: Container(
                            height: 500,
                            decoration: BoxDecoration(
                                color: const Color(0xFF1a1a1a),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.5)),
                                boxShadow: const [BoxShadow(blurRadius: 20, color: Colors.black54)]
                            ),
                            child: Column(
                                children: [
                                    // Header
                                    Container(
                                        padding: const EdgeInsets.all(16),
                                        decoration: const BoxDecoration(
                                            color: Color(0xFFD4AF37),
                                            borderRadius: BorderRadius.vertical(top: Radius.circular(24))
                                        ),
                                        child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                                const Row(
                                                    children: [
                                                        Icon(Icons.smart_toy, color: Colors.black),
                                                        SizedBox(width: 8),
                                                        Text("Smart Guide AI", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                                                    ],
                                                ),
                                                IconButton(
                                                    icon: const Icon(Icons.close, color: Colors.black),
                                                    onPressed: () => setState(() => _isOpen = false),
                                                )
                                            ],
                                        ),
                                    ),
                                    // Messages
                                    Expanded(
                                        child: ListView.builder(
                                            padding: const EdgeInsets.all(16),
                                            itemCount: _messages.length,
                                            itemBuilder: (context, index) {
                                                final msg = _messages[index];
                                                final isUser = msg['isUser'];
                                                return Align(
                                                    alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                                                    child: Container(
                                                        margin: const EdgeInsets.only(bottom: 12),
                                                        padding: const EdgeInsets.all(12),
                                                        decoration: BoxDecoration(
                                                            color: isUser ? const Color(0xFFD4AF37).withOpacity(0.2) : Colors.white10,
                                                            borderRadius: BorderRadius.circular(12)
                                                        ),
                                                        child: Text(msg['text'], style: const TextStyle(color: Colors.white)),
                                                    ),
                                                );
                                            },
                                        ),
                                    ),
                                    if (_isLoading) const LinearProgressIndicator(color: Color(0xFFD4AF37)),
                                    // Input
                                    Padding(
                                        padding: const EdgeInsets.all(12),
                                        child: Row(
                                            children: [
                                                Expanded(
                                                    child: TextField(
                                                        controller: _controller,
                                                        style: const TextStyle(color: Colors.white),
                                                        decoration: InputDecoration(
                                                            hintText: "Ask anything...",
                                                            hintStyle: const TextStyle(color: Colors.grey),
                                                            filled: true,
                                                            fillColor: Colors.white10,
                                                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                                                            contentPadding: const EdgeInsets.symmetric(horizontal: 20)
                                                        ),
                                                        onSubmitted: (_) => _sendMessage(),
                                                    ),
                                                ),
                                                const SizedBox(width: 8),
                                                CircleAvatar(
                                                    backgroundColor: const Color(0xFFD4AF37),
                                                    child: IconButton(
                                                        icon: const Icon(Icons.send, color: Colors.black, size: 20),
                                                        onPressed: _sendMessage,
                                                    ),
                                                )
                                            ],
                                        ),
                                    )
                                ],
                            ),
                        ),
                    )
                )
            ],
        );
    }

    // Minimized FAB state
    return Positioned(
        right: 20,
        bottom: 100, // Above bottom nav usually
        child: Material(
            color: Colors.transparent,
            child: InkWell(
                onTap: () => setState(() => _isOpen = true),
                borderRadius: BorderRadius.circular(30),
                child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: const Color(0xFFD4AF37),
                        shape: BoxShape.circle,
                        boxShadow: const [BoxShadow(blurRadius: 10, color: Colors.black45)],
                        border: Border.all(color: Colors.white24, width: 2)
                    ),
                    child: const Icon(Icons.smart_toy, color: Colors.black, size: 32),
                ),
            ),
        ),
    );
  }
}
