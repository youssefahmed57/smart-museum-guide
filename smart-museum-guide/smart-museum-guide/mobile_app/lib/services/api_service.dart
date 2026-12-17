import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models.dart';
import 'api_client.dart';

class ApiService {
  // ✅ استخدام baseUrl الديناميكي من ApiClient
  static String get _baseUrl => ApiClient.baseUrl;
  static const Duration _timeout = Duration(seconds: 30);


  String? _accessToken;
  String? _refreshToken;
  String? _visitorId;

  bool get isLoggedIn => _accessToken != null && _accessToken!.isNotEmpty;
  String? get visitorId => _visitorId;
  String? get accessToken => _accessToken;

  Future<void> loadSavedTokens() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _accessToken = prefs.getString('access_token');
      _refreshToken = prefs.getString('refresh_token');
      _visitorId = prefs.getString('visitor_id');
      print('🔐 [API] Tokens loaded: ${_accessToken != null ? "Success" : "None"}');
    } catch (e) {
      print('❌ [API] Error loading tokens: $e');
    }
  }

  Map<String, String> _headers({bool withAuth = false}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (withAuth) {
      if (_accessToken != null && _accessToken!.isNotEmpty) {
        headers['Authorization'] = 'Bearer $_accessToken';
        // ✅ إضافة تتبع لمحتوى الـ Header (فقط أول 10 أحرف للأمان)
        print('🔑 [ApiService] Sending with Auth: Bearer ${_accessToken!.substring(0, 5)}...');
      } else {
        print('⚠️ [ApiService] Warning: withAuth is TRUE but no token found!');
      }
    }
    return headers;
  }

  Future<http.Response?> _get(String path, {bool withAuth = false, Map<String, String>? queryParams}) async {
    try {
      final uri = Uri.parse('$_baseUrl$path').replace(queryParameters: queryParams);
      final response = await http.get(uri, headers: _headers(withAuth: withAuth)).timeout(_timeout);
      
      print('🌐 [API GET] $path | Status: ${response.statusCode}');
      if (response.statusCode != 200) {
        print('❌ [API ERROR] ${response.statusCode} Response: ${response.body}');
        if (response.statusCode == 401) {
          print('🔐 [API] 401 Unauthorized detected. Clearing expired tokens...');
          _accessToken = null;
          final prefs = await SharedPreferences.getInstance();
          await prefs.remove('access_token');
        }
      }
      return response;
    } catch (e) {
      print('❌ [API NETWORK ERROR] GET $path: $e');
      return null;
    }
  }

  Future<http.Response?> _post(String path, {Map<String, dynamic>? body, bool withAuth = false, Map<String, String>? queryParams}) async {
    try {
      final uri = Uri.parse('$_baseUrl$path').replace(queryParameters: queryParams);
      final response = await http.post(
        uri,
        headers: _headers(withAuth: withAuth),
        body: body != null ? json.encode(body) : null,
      ).timeout(_timeout);

      print('🌐 [API POST] $path | Status: ${response.statusCode}');
      if (response.statusCode != 200) {
        print('❌ [API ERROR] ${response.statusCode} Response: ${response.body}');
        if (response.statusCode == 401) {
          print('🔐 [API] 401 Unauthorized detected. Clearing expired tokens...');
          _accessToken = null;
          final prefs = await SharedPreferences.getInstance();
          await prefs.remove('access_token');
          // Note: AppProvider will detect this on the next check or through the thrown exception
        }
      }
      return response;
    } catch (e) {
      print('❌ [API NETWORK ERROR] POST $path: $e');
      return null;
    }
  }

  Future<http.Response?> _put(String path, {Map<String, dynamic>? body, bool withAuth = false, Map<String, String>? queryParams}) async {
    try {
      final uri = Uri.parse('$_baseUrl$path').replace(queryParameters: queryParams);
      return await http.put(
        uri,
        headers: _headers(withAuth: withAuth),
        body: body != null ? json.encode(body) : null,
      ).timeout(_timeout);
    } catch (e) {

      return null;
    }
  }

  Future<http.Response?> _delete(String path, {bool withAuth = false, Map<String, String>? queryParams}) async {
    try {
      final uri = Uri.parse('$_baseUrl$path').replace(queryParameters: queryParams);
      return await http.delete(uri, headers: _headers(withAuth: withAuth)).timeout(_timeout);
    } catch (e) {

      return null;
    }
  }

  dynamic _extractData(dynamic body) {
    if (body is Map<String, dynamic>) {
      if (body.containsKey('data')) return body['data'];
      if (body.containsKey('detail')) throw Exception(body['detail']);
      return body;
    }
    return body;
  }

  List<dynamic> _extractList(dynamic body) {
    final data = _extractData(body);
    return data is List ? data : [];
  }

  Map<String, dynamic>? _extractItem(dynamic body) {
    final data = _extractData(body);
    return data is Map<String, dynamic> ? data : null;
  }

  // Auth Methods
  Future<Map<String, dynamic>?> login({String? email, String? phone, String? password}) async {
    final body = <String, dynamic>{};
    if (email != null) body['email'] = email;
    if (phone != null) body['phone'] = phone;
    if (password != null) body['password'] = password;

    final response = await _post('/api/mobile/auth/login', body: body);
    if (response != null && response.statusCode == 200) {
      final result = _extractData(json.decode(response.body));
      _accessToken = result['access_token'];
      _refreshToken = result['refresh_token'];
      _visitorId = result['visitor_id']?.toString();
      
      final prefs = await SharedPreferences.getInstance();
      if (_accessToken != null) await prefs.setString('access_token', _accessToken!);
      if (_refreshToken != null) await prefs.setString('refresh_token', _refreshToken!);
      if (_visitorId != null) await prefs.setString('visitor_id', _visitorId!);
      
      return result;
    }
    return null;
  }

  Future<Map<String, dynamic>?> register({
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

    final response = await _post('/api/mobile/auth/register', body: body);
    if (response != null && response.statusCode == 200) {
      final result = _extractData(json.decode(response.body));
      _accessToken = result['access_token'];
      _refreshToken = result['refresh_token'];
      _visitorId = result['visitor_id']?.toString();
      
      final prefs = await SharedPreferences.getInstance();
      if (_accessToken != null) await prefs.setString('access_token', _accessToken!);
      if (_refreshToken != null) await prefs.setString('refresh_token', _refreshToken!);
      if (_visitorId != null) await prefs.setString('visitor_id', _visitorId!);
      
      return result;
    }
    return null;
  }


  Future<void> logout() async {
    _accessToken = null;
    _refreshToken = null;
    _visitorId = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
    await prefs.remove('visitor_id');
  }

  // Museums
  Future<List<Museum>> fetchMuseums({dynamic lang = 'ar'}) async {
    final langStr = lang is Language ? lang.name : lang.toString();
    final response = await _get('/api/mobile/museums', queryParams: {'lang': langStr});
    
    if (response != null && response.statusCode == 200) {
      print('📦 [API] Museums response: ${response.body.substring(0, response.body.length > 200 ? 200 : response.body.length)}...');
      final list = _extractList(json.decode(response.body));
      print('🏛️ [API] Found ${list.length} museums');
      return list.map((m) {
        try {
          return Museum.fromJson(_normalizeMuseum(m, langStr));
        } catch (e) {
          print('❌ [API] Error parsing museum: $e');
          print('📝 [API] Problematic museum data: $m');
          rethrow;
        }
      }).toList();
    }
    return [];
  }

  Future<Museum?> fetchMuseumById(String museumId, {dynamic lang = 'ar'}) async {
    final langStr = lang is Language ? lang.name : lang.toString();
    final response = await _get('/api/mobile/museums/$museumId', queryParams: {'lang': langStr});
    
    if (response != null && response.statusCode == 200) {
      final item = _extractItem(json.decode(response.body));
      if (item != null) return Museum.fromJson(_normalizeMuseum(item, langStr));
    }
    return null;
  }

  // Bookings
  Future<List<TicketType>> getMuseumTickets(String museumId) async {
    final response = await _get('/api/mobile/museums/$museumId/tickets');
    if (response != null && response.statusCode == 200) {
      final data = _extractData(json.decode(response.body));
      final List ticketTypes = data['ticket_types'] ?? [];
      return ticketTypes.map((t) => TicketType.fromJson(t)).toList();
    }
    return [];
  }

  Future<List<TimeSlot>> getMuseumSlots(String museumId, String date) async {
    final response = await _get('/api/mobile/museums/$museumId/slots', queryParams: {'date': date});
    if (response != null && response.statusCode == 200) {
      final data = _extractData(json.decode(response.body));
      final List timeSlots = data['time_slots'] ?? [];
      return timeSlots.map((s) => TimeSlot.fromJson(s)).toList();
    }
    return [];
  }

  Future<Map<String, dynamic>?> createBooking({
    required String museumId,
    required String ticketType,
    required String slotId,
    required String originalSlotId,
    required String bookingDate,
    int visitorCount = 1,
  }) async {
    final body = {
      'museum_id': museumId,
      'ticket_type': ticketType,
      'slot_id': slotId,
      'original_slot_id': originalSlotId,
      'visitor_count': visitorCount,
      'booking_date': bookingDate,
      'visitor_id': _visitorId, // ✅ تم إضافة معرف الزائر لربط الحجز بالمستخدم
    };
    
    // ✅ سجل البيانات المرسلة للتأكد من صحتها (تأكد من وجود الـ visitor_id والـ token)
    print('📤 [API] POST /api/mobile/bookings | VisitorID: $_visitorId');
    print('📤 [API] Body: ${json.encode(body)}');
    
    final response = await _post('/api/mobile/bookings', withAuth: true, body: body);
    
    if (response != null) {
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        return _extractData(decoded);
      } else if (response.statusCode == 401) {
        print('❌ [ApiService] 401 Unauthorized - Token is likely expired or invalid.');
        throw Exception('UNAUTHORIZED'); // نلقي خطأ محدد يمكن للـ Provider التقاطه
      } else {
        print('❌ [ApiService] Booking failed with status: ${response.statusCode}');
        throw Exception('FAILED_WITH_STATUS_${response.statusCode}');
      }
    }
    return null;
  }

  Future<List<Booking>> getMyBookings({String? status}) async {
    final params = status != null ? {'status': status} : null;
    final response = await _get('/api/mobile/bookings', withAuth: true, queryParams: params);
    if (response != null && response.statusCode == 200) {
      final data = _extractData(json.decode(response.body));
      final List bookings = data['bookings'] ?? [];
      return bookings.map((b) => Booking.fromJson(b)).toList();
    }
    return [];
  }

  Future<Map<String, dynamic>?> checkTicketStatus(String bookingId) async {
    final response = await _get('/api/mobile/bookings/$bookingId/status', withAuth: true);
    if (response != null && response.statusCode == 200) {
      return json.decode(response.body);
    }
    return null;
  }

  Future<Map<String, dynamic>?> verifySession() async {
    final response = await _get('/api/mobile/visitor/verify-session', withAuth: true);
    if (response != null && response.statusCode == 200) {
      final decoded = json.decode(response.body);
      return _extractData(decoded);
    }
    return null;
  }

  // Exhibits
  Future<List<Artifact>> fetchExhibits({String? museumId, String lang = 'ar'}) async {
    final params = {'lang': lang, if (museumId != null) 'museum_id': museumId};
    final response = await _get('/api/mobile/exhibits', queryParams: params);
    if (response != null && response.statusCode == 200) {
      final list = _extractList(json.decode(response.body));
      return list.map((m) => Artifact.fromJson(_normalizeExhibit(m, lang))).toList();
    }
    return [];
  }

  Future<Artifact?> fetchExhibitById(String exhibitId, {String lang = 'ar'}) async {
    final response = await _get('/api/mobile/exhibits/$exhibitId', queryParams: {'lang': lang});
    if (response != null && response.statusCode == 200) {
      final item = _extractItem(json.decode(response.body));
      if (item != null) return Artifact.fromJson(_normalizeExhibit(item, lang));
    }
    return null;
  }

  /// Identify an exhibit by NFC UID via the backend API.
  /// Returns the [Artifact] if found, or null if not registered in the DB.
  Future<Artifact?> identifyByNfc(String nfcUid, {String lang = 'ar'}) async {
    print('📡 [NFC] Identifying tag UID: $nfcUid via backend API');
    final response = await _post(
      '/api/mobile/identify',
      body: {'type': 'nfc', 'value': nfcUid},
    );
    if (response != null && response.statusCode == 200) {
      final item = _extractItem(json.decode(response.body));
      if (item != null) {
        print('✅ [NFC] Exhibit found: ${item["name"] ?? item["name_ar"]}');
        return Artifact.fromJson(_normalizeExhibit(item, lang));
      }
    }
    print('❌ [NFC] No exhibit registered for UID: $nfcUid');
    return null;
  }

  Future<String?> getExhibitAudio(String exhibitId) async {
    final response = await _get('/api/mobile/exhibits/$exhibitId/audio');
    if (response != null && response.statusCode == 200) {
      final data = _extractData(json.decode(response.body));
      final audioUrl = data['audio_url'] ?? data['data']?['audio_url'];
      return audioUrl != null ? '$_baseUrl$audioUrl' : null;
    }
    return null;
  }

  // Favorites
  Future<bool> addFavorite(String exhibitId) async {
    final response = await _post('/api/mobile/favorites/$exhibitId', withAuth: true);
    return response != null && response.statusCode == 200;
  }

  Future<bool> removeFavorite(String exhibitId) async {
    final response = await _delete('/api/mobile/favorites/$exhibitId', withAuth: true);
    return response != null && response.statusCode == 200;
  }

  // Normalization
  Map<String, dynamic> _normalizeMuseum(Map<String, dynamic> raw, String lang) {
    final id = raw['id']?.toString() ?? raw['_id']?.toString() ?? '';
    final name = raw['name'];
    final description = raw['description'] ?? '';
    final location = raw['location'] ?? '';
    final thumbnail = raw['thumbnail']?.toString() ?? raw['imageUrl']?.toString() ?? '';
    final images = raw['images'] as List? ?? [];
    final exhibitsCount = raw['exhibits_count'] ?? 0;
    final openingHours = raw['opening_hours'] ?? '09:00 AM - 05:00 PM';
    
    final ratingRaw = raw['rating'] ?? raw['average_rating'] ?? raw['avg_rating'] ?? 4.5;
    double ratingValue = (ratingRaw is Map) 
        ? ((ratingRaw['average'] as num?)?.toDouble() ?? (ratingRaw['avg'] as num?)?.toDouble() ?? 4.5)
        : (ratingRaw as num).toDouble();

    Map<String, dynamic> ticketPrice = {
      'adult': 100.0,
      'student': 50.0,
      'foreigner': 200.0,
      'currency': {'ar': 'ج.م', 'en': 'EGP'},
    };
    
    if (raw['ticket_price'] is Map) {
      final tp = raw['ticket_price'] as Map;
      ticketPrice['adult'] = (tp['adult'] ?? tp['egyptian'] ?? 100).toDouble();
      ticketPrice['student'] = (tp['student'] ?? 50).toDouble();
      ticketPrice['foreigner'] = (tp['foreigner'] ?? 200).toDouble();
    }

    String getImageUrl(String path) {
      if (path.isEmpty) return 'assets/images/museum_gem.png';
      return path.startsWith('http') ? path : '$_baseUrl$path';
    }

    return {
      'id': id,
      'name': name is Map ? name : {'ar': name.toString(), 'en': name.toString()},
      'description': description is Map ? description : {'ar': description.toString(), 'en': description.toString()},
      'imageUrl': getImageUrl(thumbnail.isNotEmpty ? thumbnail : (images.isNotEmpty ? images.first.toString() : '')),
      'region': location.toString().isEmpty ? 'Cairo' : location.toString().split(' ').first,
      'type': 'museum',
      'location': {'address': {'ar': location.toString(), 'en': location.toString()}, 'googleMapUrl': 'https://maps.google.com/?q=$name'},
      'ticket_price': ticketPrice,
      'rating': ratingValue,
      'opening_hours': openingHours,
      'exhibits_count': exhibitsCount,
      'features': (raw['features'] as List?)?.map((e) => e.toString()).toList() ?? ['wifi', 'cafe', 'audioGuide'],
      'contact_email': raw['contact_email'],
      'contact_phone': raw['contact_phone'],
    };
  }

  Map<String, dynamic> _normalizeExhibit(Map<String, dynamic> raw, String lang) {
    final id = raw['id']?.toString() ?? raw['_id']?.toString() ?? '';
    final name = raw['name']?.toString() ?? '';
    final photos = (raw['photos'] as List?)?.map((e) => e.toString()).toList() ?? [];
    final thumbnail = raw['thumbnail']?.toString() ?? (photos.isNotEmpty ? photos.first : null);

    return {
      'id': id,
      'museumId': raw['museum_id']?.toString() ?? '',
      'museumName': raw['museum_name']?.toString() ?? '',
      'name': {'ar': raw['name_ar']?.toString() ?? name, 'en': name},
      'description': {'ar': raw['description_ar']?.toString() ?? raw['description']?.toString() ?? '', 'en': raw['description']?.toString() ?? ''},
      'images': photos.map((p) => p.startsWith('http') ? p : '$_baseUrl$p').toList(),
      'thumbnail': thumbnail != null ? (thumbnail.startsWith('http') ? thumbnail : '$_baseUrl$thumbnail') : null,
      'audioUrl': raw['audio_url'] != null ? (raw['audio_url'].toString().startsWith('http') ? raw['audio_url'] : '$_baseUrl${raw['audio_url']}') : null,
      'locationInMuseum': raw['location']?.toString() ?? raw['locationInMuseum']?.toString() ?? '',
      'location': raw['location']?.toString() ?? raw['locationInMuseum']?.toString(),
      'nfc_id': raw['nfc_id'] ?? raw['nfc_tag_id'] ?? raw['nfcTagId'] ?? raw['beacon_id'],
      'beacon_id': raw['beacon_id'],
      'category': 'artifact',
      'isFavorite': raw['is_favorite'] ?? false,
    };
  }
}
