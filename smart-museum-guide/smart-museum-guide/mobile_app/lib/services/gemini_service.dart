
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models.dart' as app_models;

// You should set this in an environment variable or a configuration file in a real app.
const String _kApiKey = 'AIzaSyAuY2LeCXK9I3en48TSeFFW9YTAhmludlk'; 

class GeminiService {
  late final GenerativeModel _model;
  bool _isInitialized = false;

  void init(String apiKey) {
    _model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: apiKey);
    _isInitialized = true;
  }

  Future<String> generateResponse(String prompt, dynamic lang) async {
    final langStr = lang is app_models.Language ? lang.name : lang.toString();
    
    if (!_isInitialized) {
      if (_kApiKey != 'TODO_ENTER_YOUR_API_KEY_HERE') {
          init(_kApiKey);
      } else {
          return langStr == 'ar'
          ? "عذرًا، مفتاح API غير مضبوط."
          : "Sorry, API Key is not set.";
      }
    }

    try {
      final systemInstruction = langStr == 'ar'
          ? "أنت مساعد ذكي للمتحف. أجب باختصار ومودة."
          : "You are a smart museum guide assistant. Answer briefly and kindly.";
      
      final content = [Content.text('$systemInstruction\n\nUser: $prompt')];
      final response = await _model.generateContent(content);
      return response.text ?? (langStr == 'ar' ? "لا يوجد رد." : "No response.");
    } catch (e) {
      return langStr == 'ar'
          ? "حدث خطأ في الاتصال: $e"
          : "Connection error: $e";
    }
  }
}
