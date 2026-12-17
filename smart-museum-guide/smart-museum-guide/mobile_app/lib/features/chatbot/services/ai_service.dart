import '../../../services/api_client.dart';

class AiService {
  final ApiClient _apiClient;

  AiService(this._apiClient);

  Future<String> askChatbot(String question, {String? contextInfo, String lang = 'ar'}) async {
    final body = {
      'question': question,
      'context': contextInfo,
      'language': lang,
    };
    final response = await _apiClient.post('/api/mobile/ai/chat', body: body, withAuth: true);
    final data = _extractData(response);
    return data['reply'] ?? 'عذراً، لم أتمكن من الإجابة في الوقت الحالي.';
  }

  Future<Map<String, dynamic>> generatePlannerItinerary({
    required String city,
    required String duration,
    required List<String> interests,
    String lang = 'ar'
  }) async {
    final body = {
      'city': city,
      'duration': duration,
      'interests': interests,
      'language': lang,
    };
    final response = await _apiClient.post('/api/mobile/ai/planner', body: body, withAuth: true);
    return _extractData(response);
  }

  dynamic _extractData(dynamic body) {
    if (body is Map<String, dynamic>) {
      if (body.containsKey('data')) return body['data'];
      return body;
    }
    return body;
  }
}
