import 'package:shared_preferences/shared_preferences.dart';
import '../../../services/api_client.dart';

class AuthService {
  final ApiClient _apiClient;

  AuthService(this._apiClient);

  Future<Map<String, dynamic>> login({String? email, String? phone, String? password}) async {
    final body = <String, dynamic>{};
    if (email != null) body['email'] = email;
    if (phone != null) body['phone'] = phone;
    if (password != null) body['password'] = password;

    final response = await _apiClient.post('/api/mobile/auth/login', body: body);
    
    // Extract data
    final result = _extractData(response);
    
    // Save tokens locally and configure API Client
    if (result['access_token'] != null) {
      await _saveSession(
        result['access_token'],
        result['refresh_token'],
        result['visitor_id']?.toString(),
      );
    }
    
    return result;
  }

  Future<Map<String, dynamic>> register({
    required String name,
    String? password,
    String? email,
    String? phone,
    String languagePreference = 'ar',
  }) async {
    final body = {
      'name': name,
      'password': password,
      'language_preference': languagePreference,
      if (email != null) 'email': email,
      if (phone != null) 'phone': phone,
    };

    final response = await _apiClient.post('/api/mobile/auth/register', body: body);
    
    final result = _extractData(response);
    
    if (result['access_token'] != null) {
      await _saveSession(
        result['access_token'],
        result['refresh_token'],
        result['visitor_id']?.toString(),
      );
    }

    return result;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
    await prefs.remove('visitor_id');
    _apiClient.clearToken();
  }

  Future<void> _saveSession(String access, String? refresh, String? visitorId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', access);
    if (refresh != null) await prefs.setString('refresh_token', refresh);
    if (visitorId != null) await prefs.setString('visitor_id', visitorId);
    _apiClient.setToken(access);
  }

  dynamic _extractData(dynamic body) {
    if (body is Map<String, dynamic>) {
      if (body.containsKey('data')) return body['data'];
      return body;
    }
    return body;
  }
}
