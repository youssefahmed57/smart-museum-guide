import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../models.dart';

// ─── Knowledge Base ────────────────────────────────────────────────────────
const Map<String, Map<String, String>> _kb = {
  'ramses': {
    'en': 'Ramses II (c. 1303–1213 BC) was the third pharaoh of the Nineteenth Dynasty — often regarded as Egypt\'s greatest ruler. His 66-year reign saw the construction of Abu Simbel, the Ramesseum, and the famous Battle of Kadesh.',
    'ar': 'رمسيس الثاني (حوالي 1303–1213 ق.م) كان الفرعون الثالث من الأسرة التاسعة عشرة، ويُعدّ أعظم حكام مصر. شهد حكمه البالغ 66 عامًا بناء أبو سمبل والرامسيوم ومعركة قادش الشهيرة.',
  },
  'tutankhamun': {
    'en': 'Tutankhamun (c. 1341–1323 BC) became pharaoh at age 9 and ruled until ~19. His nearly intact tomb, discovered in 1922 by Howard Carter, contained over 5,000 artefacts — including the iconic 11 kg solid-gold death mask.',
    'ar': 'توت عنخ آمون (حوالي 1341–1323 ق.م) أصبح فرعونًا في سن التاسعة وحكم حتى عمر 19 تقريبًا. مقبرته التي اكتشفها هوارد كارتر عام 1922 احتوت على أكثر من 5000 قطعة أثرية — منها قناع الموت الذهبي الشهير.',
  },
  'pyramid': {
    'en': 'The Great Pyramid of Giza was built c. 2560 BC for Pharaoh Khufu. Standing 146.6 m tall, it remained the world\'s tallest man-made structure for over 3,800 years. It\'s constructed from ~2.3 million stone blocks.',
    'ar': 'بُني الهرم الأكبر بالجيزة حوالي 2560 ق.م للفرعون خوفو. بارتفاع 146.6 م، ظلّ أطول هيكل صنعه الإنسان لأكثر من 3800 عام، ويتكوّن من نحو 2.3 مليون كتلة حجرية.',
  },
  'sphinx': {
    'en': 'The Great Sphinx of Giza is a 73-metre limestone statue with a human head and lion\'s body. Built during Pharaoh Khafre\'s reign (~2500 BC), it\'s one of the oldest and largest monolithic statues in the world.',
    'ar': 'أبو الهول بالجيزة تمثال حجري طوله 73 مترًا برأس إنسان وجسم أسد. بُني في عهد الفرعون خفرع (~2500 ق.م)، وهو من أقدم وأكبر التماثيل الأحادية في العالم.',
  },
  'mummy': {
    'en': 'Ancient Egyptian mummification took ~70 days. Organs were removed and stored in canopic jars, the body dried with natron salt, then wrapped in linen. The heart was left inside — Egyptians believed it held the soul.',
    'ar': 'التحنيط المصري القديم استغرق نحو 70 يومًا. كانت الأعضاء تُزال وتُحفظ في أواني كانوبية، الجسم يُجفَّف بالنطرون ثم يُلفّ بالكتان. القلب كان يُترك داخل الجسم — إذ اعتقد المصريون أنه يحمل الروح.',
  },
  'canopic': {
    'en': 'Canopic jars were used to store mummified organs. Four jars held the lungs (Hapy — baboon head), intestines (Qebehsenuef — falcon head), stomach (Duamutef — jackal head) and liver (Imsety — human head).',
    'ar': 'الأواني الكانوبية استُخدمت لحفظ الأعضاء المحنّطة. أربع أوانٍ: الرئتان (حابي - رأس قرد البابون)، الأمعاء (قبح سنوف - رأس صقر)، المعدة (دواموتف - رأس ابن آوى)، الكبد (إمسيتي - رأس إنسان).',
  },
  'book of the dead': {
    'en': 'The Book of the Dead was a collection of magical spells to guide the deceased through the Duat (underworld). The most famous spell involved the "Weighing of the Heart" — if the heart was lighter than Ma\'at\'s feather, the soul entered paradise.',
    'ar': 'كتاب الموتى كان مجموعة من التعاويذ السحرية لإرشاد الميت عبر عالم الدوات. أشهر تعويذة هي "وزن القلب" — إذا كان القلب أخفّ من ريشة ماعت، دخلت الروح الجنة.',
  },
  'gold mask': {
    'en': 'Tutankhamun\'s golden death mask weighs 11 kg and is made of solid gold with blue glass and semi-precious stones. It covered the head of the pharaoh\'s mummy and is now displayed at the Egyptian Museum in Cairo.',
    'ar': 'قناع توت عنخ آمون الذهبي يزن 11 كجم ومصنوع من الذهب الخالص مع زجاج أزرق وأحجار كريمة. كان يُغطّي رأس مومياء الفرعون وهو معروض الآن في المتحف المصري بالقاهرة.',
  },
  'royal entrance': {
    'en': 'The Royal Entrance was the grand gateway through which only high priests and royalty could pass. Hieroglyphs carved into the lintel record the names of gods invoked for protection of the tomb.',
    'ar': 'المدخل الملكي كان البوابة الكبرى التي لا يعبرها إلا الكهنة والملوك. النقوش الهيروغليفية المحفورة في العتبة تسجّل أسماء الآلهة المستدعاة لحماية المقبرة.',
  },
};

const Map<String, String> _defaultResponse = {
  'en': 'Great question! Ancient Egypt is endlessly fascinating. I don\'t have specific details on that right now, but try exploring the artefacts nearby — or ask me about Ramses II, Tutankhamun, the Pyramids, the Sphinx, or mummification!',
  'ar': 'سؤال رائع! مصر القديمة لا تنتهي عجائبها. ليس لديّ تفاصيل محددة حول هذا الآن، لكن جرّب استكشاف القطع الأثرية القريبة — أو اسألني عن رمسيس الثاني، توت عنخ آمون، الأهرامات، أبو الهول، أو التحنيط!',
};

// Per-mission context responses
const Map<String, Map<String, String>> _missionContext = {
  'm1': {
    'en': '🏛️ You\'re at the Royal Entrance — this threshold was sacred. Only those granted royal favour could enter. Notice the cartouche above: it spells out the pharaoh\'s divine name.',
    'ar': '🏛️ أنت عند المدخل الملكي — هذه العتبة كانت مقدسة. فقط من نالوا الحظوة الملكية يمكنهم الدخول. لاحظ الخرطوشة في الأعلى: إنها تُهجّي الاسم الإلهي للفرعون.',
  },
  'm2': {
    'en': '✨ You\'ve reached the Golden Treasures hall! The 11 kg golden death mask before you is arguably the most valuable artefact ever discovered. Scan it to unlock its full story!',
    'ar': '✨ وصلت إلى قاعة الكنوز الذهبية! قناع الموت الذهبي أمامك يزن 11 كجم وهو على الأرجح أثمن قطعة أثرية اكتُشفت على الإطلاق. امسحه لتفتح قصته الكاملة!',
  },
  'm3': {
    'en': '🏺 The Hidden Chamber holds the four canopic jars. Each is guarded by a son of Horus. The organs inside have been preserved for over 3,300 years!',
    'ar': '🏺 الغرفة المخفية تضم الأربع أواني الكانوبية. كل واحدة يحرسها أحد أبناء حورس. الأعضاء بداخلها محفوظة منذ أكثر من 3300 عام!',
  },
  'm4': {
    'en': '📜 The Hall of Eternal Afterlife — the final chapter. The walls here are painted with spells from the Book of the Dead. You\'ve completed the sacred journey of the pharaoh\'s soul!',
    'ar': '📜 قاعة الحياة الأبدية — الفصل الأخير. الجدران هنا مزيّنة بتعاويذ كتاب الموتى. لقد أكملت الرحلة المقدسة لروح الفرعون!',
  },
};

// ─── Widget ────────────────────────────────────────────────────────────────
class TourChatbotScreen extends StatefulWidget {
  final bool isStandalone;
  final String? currentMissionId;

  const TourChatbotScreen({
    super.key,
    this.isStandalone = false,
    this.currentMissionId,
  });

  @override
  State<TourChatbotScreen> createState() => _TourChatbotScreenState();
}

class _TourChatbotScreenState extends State<TourChatbotScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _sendGreeting());
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendGreeting() {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final isAr = appProvider.language == Language.ar;
    final missionId = widget.currentMissionId;

    String greeting;
    if (missionId != null && _missionContext.containsKey(missionId)) {
      greeting = _missionContext[missionId]![isAr ? 'ar' : 'en']!;
    } else {
      greeting = isAr
          ? 'مرحباً! 👋 أنا رانا، مرشدتك السياحية الذكية.\n\nيمكنني مساعدتك في:\n• معلومات عن الفراعنة\n• أسرار المقابر\n• تاريخ القطع الأثرية\n• إرشادك خلال المهام\n\nاسألني أي شيء!'
          : 'Hello! 👋 I\'m Rana, your AI tour guide.\n\nI can help you with:\n• Pharaoh histories\n• Tomb secrets\n• Artefact stories\n• Mission guidance\n\nAsk me anything!';
    }

    setState(() {
      _messages.add(_ChatMessage(text: greeting, isUser: false, timestamp: DateTime.now(), isProactive: missionId != null));
    });
  }

  String _getResponse(String query, bool isAr) {
    final q = query.toLowerCase();
    final lang = isAr ? 'ar' : 'en';

    // Check mission context first
    final missionId = widget.currentMissionId;
    if ((q.contains('where') || q.contains('أين') || q.contains('here') || q.contains('هنا')) && missionId != null) {
      return _missionContext[missionId]?[lang] ?? _defaultResponse[lang]!;
    }

    // Knowledge base matching
    for (final entry in _kb.entries) {
      if (q.contains(entry.key)) return entry.value[lang]!;
    }

    // Arabic keyword aliases
    if (q.contains('رمسيس')) return _kb['ramses']![lang]!;
    if (q.contains('توت')) return _kb['tutankhamun']![lang]!;
    if (q.contains('هرم') || q.contains('اهرام') || q.contains('أهرام')) return _kb['pyramid']![lang]!;
    if (q.contains('ابو الهول') || q.contains('أبو الهول')) return _kb['sphinx']![lang]!;
    if (q.contains('تحنيط') || q.contains('مومياء')) return _kb['mummy']![lang]!;
    if (q.contains('كانوبي') || q.contains('اوان')) return _kb['canopic']![lang]!;
    if (q.contains('كتاب الموت') || q.contains('دوات')) return _kb['book of the dead']![lang]!;
    if (q.contains('قناع') || q.contains('ذهبي')) return _kb['gold mask']![lang]!;
    if (q.contains('مدخل') || q.contains('بوابة')) return _kb['royal entrance']![lang]!;

    return _defaultResponse[lang]!;
  }

  void _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final isAr = appProvider.language == Language.ar;

    setState(() {
      _messages.add(_ChatMessage(text: text, isUser: true, timestamp: DateTime.now()));
      _controller.clear();
      _isTyping = true;
    });
    _scrollToBottom();

    await Future.delayed(const Duration(milliseconds: 900));

    final response = _getResponse(text, isAr);
    setState(() {
      _isTyping = false;
      _messages.add(_ChatMessage(text: response, isUser: false, timestamp: DateTime.now()));
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  List<String> _getSuggestions(bool isAr, String? missionId) {
    if (missionId == 'm1') {
      return isAr
          ? ['ما معنى الخرطوشة؟', 'من كان يدخل المقبرة؟', 'ما هي الهيروغليفية؟']
          : ['What is a cartouche?', 'Who could enter the tomb?', 'What are hieroglyphics?'];
    } else if (missionId == 'm2') {
      return isAr
          ? ['ما وزن قناع توت عنخ آمون؟', 'من اكتشف المقبرة؟', 'ماذا وُجد في الغرفة؟']
          : ['How heavy is the gold mask?', 'Who discovered the tomb?', 'What was in the chamber?'];
    } else if (missionId == 'm3') {
      return isAr
          ? ['ما هي الأواني الكانوبية؟', 'كيف التحنيط؟', 'من حرس المقبرة؟']
          : ['What are canopic jars?', 'How was mummification done?', 'Who guarded the tomb?'];
    } else if (missionId == 'm4') {
      return isAr
          ? ['ما هو كتاب الموتى؟', 'ما هو وزن القلب؟', 'ما هي الحياة الآخرة؟']
          : ['What is the Book of the Dead?', 'What is the weighing of the heart?', 'What is the afterlife?'];
    }
    return isAr
        ? ['مين رمسيس الثاني؟', 'ازاي بنوا الأهرامات؟', 'ما هو التحنيط؟']
        : ['Who is Ramses II?', 'How were pyramids built?', 'What is mummification?'];
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final isAr = appProvider.language == Language.ar;
    final suggestions = _getSuggestions(isAr, widget.currentMissionId);

    final content = Column(
      children: [
        // Header
        if (!widget.isStandalone) _buildHeader(isAr),

        // Suggestions
        _buildSuggestions(suggestions),

        // Messages
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            itemCount: _messages.length + (_isTyping ? 1 : 0),
            itemBuilder: (context, index) {
              if (_isTyping && index == _messages.length) {
                return _buildTypingIndicator();
              }
              return _buildBubble(_messages[index]);
            },
          ),
        ),

        // Input
        _buildInput(isAr),
      ],
    );

    if (widget.isStandalone) {
      return Scaffold(
        backgroundColor: const Color(0xFF0A0A0A),
        appBar: AppBar(
          title: Text(isAr ? 'المرشدة السياحية رانا' : 'AI Guide: Rana'),
          backgroundColor: const Color(0xFF0D0D0D),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: content,
      );
    }
    return content;
  }

  Widget _buildHeader(bool isAr) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        border: Border(
          bottom: BorderSide(color: const Color(0xFFD4AF37).withOpacity(0.2)),
        ),
      ),
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFD4AF37).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.smart_toy, color: Color(0xFFD4AF37), size: 22),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF50),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF1A1A1A), width: 1.5),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isAr ? 'رانا — مرشدتك الذكية' : 'Rana — AI Tour Guide',
                    style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                Text(isAr ? 'متصلة • تعرف موقعك الحالي' : 'Online • Context-aware',
                    style: TextStyle(color: Colors.white.withOpacity(0.45), fontSize: 11)),
              ],
            ),
          ),
          if (widget.currentMissionId != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFD4AF37).withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.3)),
              ),
              child: Text(
                isAr ? '📍 لديها السياق' : '📍 Context-aware',
                style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSuggestions(List<String> suggestions) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: const Color(0xFF111111),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: suggestions
              .map((s) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () {
                        _controller.text = s;
                        _sendMessage();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.3)),
                          color: const Color(0xFFD4AF37).withOpacity(0.07),
                        ),
                        child: Text(s,
                            style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 12)),
                      ),
                    ),
                  ))
              .toList(),
        ),
      ),
    );
  }

  Widget _buildBubble(_ChatMessage msg) {
    return Align(
      alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
        child: Column(
          crossAxisAlignment: msg.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!msg.isUser && msg.isProactive)
              Padding(
                padding: const EdgeInsets.only(bottom: 4, left: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(color: Color(0xFFD4AF37), shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 4),
                    const Text('Context hint',
                        style: TextStyle(color: Color(0xFFD4AF37), fontSize: 10, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: msg.isUser
                    ? const Color(0xFFD4AF37).withOpacity(0.18)
                    : msg.isProactive
                        ? const Color(0xFF1A1200)
                        : const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: msg.isUser ? const Radius.circular(18) : Radius.zero,
                  bottomRight: msg.isUser ? Radius.zero : const Radius.circular(18),
                ),
                border: Border.all(
                  color: msg.isUser
                      ? const Color(0xFFD4AF37).withOpacity(0.25)
                      : msg.isProactive
                          ? const Color(0xFFD4AF37).withOpacity(0.3)
                          : Colors.white.withOpacity(0.06),
                ),
              ),
              child: Text(msg.text,
                  style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.5)),
            ),
            const SizedBox(height: 4),
            Text(
              '${msg.timestamp.hour.toString().padLeft(2, '0')}:${msg.timestamp.minute.toString().padLeft(2, '0')}',
              style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(18),
            topRight: Radius.circular(18),
            bottomRight: Radius.circular(18),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.3, end: 1.0),
              duration: Duration(milliseconds: 400 + i * 150),
              curve: Curves.easeInOut,
              builder: (_, val, __) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFD4AF37).withOpacity(val),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildInput(bool isAr) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.08))),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A2A),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: _controller,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: isAr ? 'اسأل رانا...' : 'Ask Rana anything...',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 14),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _sendMessage,
              child: Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [Color(0xFFD4AF37), Color(0xFFB8860B)]),
                ),
                child: const Icon(Icons.send_rounded, color: Colors.black, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final bool isProactive;

  _ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.isProactive = false,
  });
}
