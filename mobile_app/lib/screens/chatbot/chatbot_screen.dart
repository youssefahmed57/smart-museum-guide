
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models.dart';
import '../../providers/app_provider.dart';
import '../../services/gemini_service.dart';

// Chat Message Model helper for UI
class ChatMsg {
  final String text;
  final bool isUser;
  ChatMsg({required this.text, required this.isUser});
}

class ChatbotScreen extends StatefulWidget {
  final Artifact artifact;
  const ChatbotScreen({super.key, required this.artifact});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<ChatMsg> _messages = [];
  bool _isLoading = false;
  late GeminiService _geminiService;

  @override
  void initState() {
    super.initState();
    _geminiService = GeminiService(); // Assuming initialized or singleton
    // Initial greeting
    WidgetsBinding.instance.addPostFrameCallback((_) {
        final appProvider = Provider.of<AppProvider>(context, listen: false);
        setState(() {
            _messages.add(ChatMsg(
                text: appProvider.language == Language.ar
                    ? "مرحباً! أنا دليلك الذكي لـ ${widget.artifact.name.ar}. اسألني أي شيء!"
                    : "Hello! I am your smart guide for the ${widget.artifact.name.en}. Ask me anything!",
                isUser: false
            ));
        });
    });
  }

  Future<void> _sendMessage() async {
      if (_controller.text.trim().isEmpty) return;
      
      final text = _controller.text;
      setState(() {
          _messages.add(ChatMsg(text: text, isUser: true));
          _isLoading = true;
          _controller.clear();
      });

      try {
          final appProvider = Provider.of<AppProvider>(context, listen: false);
          // Use gemini service
          // Note: generateResponse in gemini_service.dart takes (prompt, [language])
          // We need to construct a context aware prompt manually or update Service.
          // Service has generateArtifactResponse logic? No, only generateResponse.
          // Let's pass a prompt that includes artifact context.
          
          final contextPrompt = "Artifact: ${widget.artifact.name.get(appProvider.language)}\nDescription: ${widget.artifact.description.get(appProvider.language)}\nUser Question: $text";
          
          final response = await _geminiService.generateResponse(contextPrompt, appProvider.language);
          
          setState(() {
              _messages.add(ChatMsg(text: response ?? "Error generating response", isUser: false));
          });
      } catch (e) {
             setState(() {
              _messages.add(ChatMsg(text: "Error: $e", isUser: false));
          });
      } finally {
          setState(() => _isLoading = false);
      }
  }

  @override
  Widget build(BuildContext context) {
    // final appProvider = Provider.of<AppProvider>(context);

    return Scaffold(
        appBar: AppBar(
            title: Text(widget.artifact.name.get(Provider.of<AppProvider>(context).language)),
            backgroundColor: Theme.of(context).primaryColor,
            foregroundColor: Colors.black, // Dark text on gold
        ),
        body: Column(
            children: [
                Expanded(
                    child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                            final msg = _messages[index];
                            return Align(
                                alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
                                child: Container(
                                    margin: const EdgeInsets.only(bottom: 16),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                        color: msg.isUser ? Theme.of(context).primaryColor.withOpacity(0.2) : Colors.white10,
                                        borderRadius: BorderRadius.circular(16).copyWith(
                                            topRight: msg.isUser ? Radius.zero : const Radius.circular(16),
                                            topLeft: msg.isUser ? const Radius.circular(16) : Radius.zero
                                        )
                                    ),
                                    child: Text(msg.text, style: const TextStyle(color: Colors.white)),
                                ),
                            );
                        },
                    ),
                ),
                if (_isLoading) const Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator()),
                
                Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.black, border: Border(top: BorderSide(color: Colors.white10))),
                    child: Row(
                        children: [
                            Expanded(
                                child: TextField(
                                    controller: _controller,
                                    style: const TextStyle(color: Colors.white),
                                    decoration: const InputDecoration(
                                        hintText: "Ask something...",
                                        border: InputBorder.none,
                                        contentPadding: EdgeInsets.symmetric(horizontal: 16)
                                    ),
                                    onSubmitted: (_) => _sendMessage(),
                                ),
                            ),
                            IconButton(
                                icon: const Icon(Icons.send, color: Color(0xFFD4AF37)),
                                onPressed: _sendMessage,
                            )
                        ],
                    ),
                )
            ],
        ),
    );
  }
}
