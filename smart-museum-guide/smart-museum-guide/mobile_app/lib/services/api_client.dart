import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  static String get baseUrl {
    if (kIsWeb) return 'http://192.168.1.4:8000';
    return 'http://192.168.1.4:8000';
  }
  static const Duration timeout = Duration(seconds: 30);

  String? _accessToken;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _accessToken = prefs.getString('access_token');
  }

  void setToken(String token) {
    _accessToken = token;
  }

  void clearToken() {
    _accessToken = null;
  }

  Map<String, String> _headers({bool withAuth = false}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (withAuth && _accessToken != null && _accessToken!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_accessToken';
    }
    return headers;
  }

  dynamic _processResponse(http.Response response, String path) {
    print('🌐 [API] ${response.request?.method} $path | Status: ${response.statusCode}');
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isNotEmpty) {
        return json.decode(response.body);
      }
      return null;
    } else if (response.statusCode == 401) {
      print('🔐 [API] 401 Unauthorized detected.');
      throw Exception('UNAUTHORIZED');
    } else {
      print('❌ [API ERROR] ${response.statusCode} Response: ${response.body}');
      throw Exception('FAILED_WITH_STATUS_${response.statusCode}');
    }
  }

  Future<dynamic> get(String path, {bool withAuth = false, Map<String, String>? queryParams}) async {
    try {
      final uri = Uri.parse('$baseUrl$path').replace(queryParameters: queryParams);
      final response = await http.get(uri, headers: _headers(withAuth: withAuth)).timeout(timeout);
      return _processResponse(response, path);
    } catch (e) {
      print('❌ [API NETWORK ERROR] GET $path: $e');
      rethrow;
    }
  }

  Future<dynamic> post(String path, {Map<String, dynamic>? body, bool withAuth = false, Map<String, String>? queryParams}) async {
    try {
      final uri = Uri.parse('$baseUrl$path').replace(queryParameters: queryParams);
      final response = await http.post(
        uri,
        headers: _headers(withAuth: withAuth),
        body: body != null ? json.encode(body) : null,
      ).timeout(timeout);
      return _processResponse(response, path);
    } catch (e) {
      print('❌ [API NETWORK ERROR] POST $path: $e');
      rethrow;
    }
  }

  Future<dynamic> put(String path, {Map<String, dynamic>? body, bool withAuth = false, Map<String, String>? queryParams}) async {
    try {
      final uri = Uri.parse('$baseUrl$path').replace(queryParameters: queryParams);
      final response = await http.put(
        uri,
        headers: _headers(withAuth: withAuth),
        body: body != null ? json.encode(body) : null,
      ).timeout(timeout);
      return _processResponse(response, path);
    } catch (e) {
      print('❌ [API NETWORK ERROR] PUT $path: $e');
      rethrow;
    }
  }

  Future<dynamic> delete(String path, {bool withAuth = false, Map<String, String>? queryParams}) async {
    try {
      final uri = Uri.parse('$baseUrl$path').replace(queryParameters: queryParams);
      final response = await http.delete(uri, headers: _headers(withAuth: withAuth)).timeout(timeout);
      return _processResponse(response, path);
    } catch (e) {
      print('❌ [API NETWORK ERROR] DELETE $path: $e');
      rethrow;
    }
  }
}
