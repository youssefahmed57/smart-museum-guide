
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models.dart' as app_models;

// You should set this in an environment variable or a configuration file in a real app.
const String _kApiKey = 'AIzaSyBn7iWBuPgf88-3lf87jNxDrlRcgvCAnjs'; 

class GeminiService {
  late final GenerativeModel _model;
  bool _isInitialized = false;

  void init(String apiKey) {
    _model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: apiKey);
    _isInitialized = true;
  }

  Future<String> generateResponse(String prompt, app_models.Language lang) async {
    if (!_isInitialized) {
      if (_kApiKey != 'TODO_ENTER_YOUR_API_KEY_HERE') {
          init(_kApiKey);
      } else {
          return lang == app_models.Language.ar
          ? "عذرًا، مفتاح API غير مضبوط."
          : "Sorry, API Key is not set.";
      }
    }

    try {
      final systemInstruction = lang == app_models.Language.ar
          ? "أنت مساعد ذكي للمتحف. أجب باختصار ومودة."
          : "You are a smart museum guide assistant. Answer briefly and kindly.";
      
      final content = [Content.text('$systemInstruction\n\nUser: $prompt')];
      final response = await _model.generateContent(content);
      return response.text ?? (lang == app_models.Language.ar ? "لا يوجد رد." : "No response.");
    } catch (e) {
      return lang == app_models.Language.ar
          ? "حدث خطأ في الاتصال: $e"
          : "Connection error: $e";
    }
  }
}
