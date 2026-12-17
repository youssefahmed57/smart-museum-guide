import 'package:flutter/material.dart';
import '../services/gemini_service.dart'; // Assume this exists or will be updated
import '../models.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

class FloatingChatbot extends StatefulWidget {
  const FloatingChatbot({super.key});

  @override
  State<FloatingChatbot> createState() => _FloatingChatbotState();
}

class _FloatingChatbotState extends State<FloatingChatbot> {
  Offset _offset = const Offset(20, 100); // Initial position
  bool _isOpen = false;
  final TextEditingController _controller = TextEditingController();
  final GeminiService _geminiService = GeminiService(); // Or get from Provider
  final List<Map<String, String>> _messages = [];
  bool _isLoading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Set initial position to bottom-right if not set
    if (_offset == const Offset(20, 100)) {
        final size = MediaQuery.of(context).size;
        setState(() {
            _offset = Offset(size.width - 80, size.height - 100);
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Stack(
      children: [
        // 1. Overlay (Backdrop) - closes window when tapped
        if (_isOpen)
            Positioned.fill(
                child: GestureDetector(
                    onTap: () => setState(() => _isOpen = false),
                    child: Container(color: Colors.black.withOpacity(0.5)), // Dim background
                ),
            ),

        // 2. Chat Window (Fixed Center)
        if (_isOpen)
            Center(
                child: _buildChatWindow(),
            ),

        // 3. Floating Icon (Movable)
        Positioned(
          left: _offset.dx,
          top: _offset.dy,
          child: GestureDetector(
            onPanUpdate: (details) {
              setState(() {
                double newX = _offset.dx + details.delta.dx;
                double newY = _offset.dy + details.delta.dy;

                // Boundary checks
                if (newX < 0) newX = 0;
                if (newX > size.width - 60) newX = size.width - 60;
                if (newY < 0) newY = 0;
                if (newY > size.height - 60) newY = size.height - 60;

                _offset = Offset(newX, newY);
              });
            },
            child: _buildFloatingIcon(),
          ),
        ),
      ],
    );
  }

  Widget _buildFloatingIcon() {
    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        onTap: () {
            setState(() => _isOpen = !_isOpen);
        },
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: const Color(0xFFD4AF37), // Gold
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 10,
                spreadRadius: 2,
              )
            ],
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: ClipOval(
            child: const Icon(Icons.smart_toy, color: Colors.black, size: 32),
          ),
        ),
      ),
    );
  }

  Widget _buildChatWindow() {
    final appProvider = Provider.of<AppProvider>(context);

    return Material(
      color: Colors.transparent,
      child: Container(
        width: 300,
        height: 400,
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFD4AF37)),
          boxShadow: [
             BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20)
          ]
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: Color(0xFFD4AF37),
                borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    appProvider.language == Language.ar ? "المرشد الذكي" : "Smart Guide",
                    style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _isOpen = false),
                    child: const Icon(Icons.close, color: Colors.black),
                  )
                ],
              ),
            ),
            
            // Messages
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  final isUser = msg['role'] == 'user';
                  return Align(
                    alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isUser ? const Color(0xFF3A3A3A) : const Color(0xFFD4AF37).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        msg['text']!,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                      ),
                    ),
                  );
                },
              ),
            ),

            if (_isLoading)
               const Padding(
                 padding: EdgeInsets.all(8.0),
                 child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFD4AF37))),
               ),

            // Input
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: appProvider.language == Language.ar ? "اسأل شيئاً..." : "Ask something...",
                        hintStyle: TextStyle(color: Colors.grey[600], fontSize: 12),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide.none
                        ),
                        filled: true,
                        fillColor: Colors.black,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8)
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _sendMessage,
                    child: const CircleAvatar(
                      backgroundColor: Color(0xFFD4AF37),
                      radius: 20,
                      child: Icon(Icons.send, color: Colors.black, size: 18),
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final appProvider = Provider.of<AppProvider>(context, listen: false);

    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _isLoading = true;
      _controller.clear();
    });

    try {
        // Initialize if not already - ideally done once
        // _geminiService.init('YOUR_API_KEY'); // Relying on service internal logic for now
        
        final response = await _geminiService.generateResponse(text, appProvider.language);
        
        setState(() {
            _messages.add({'role': 'bot', 'text': response});
        });
    } catch (e) {
        setState(() {
            _messages.add({'role': 'bot', 'text': "Error: $e"});
        });
    } finally {
        setState(() => _isLoading = false);
    }
  }
}
