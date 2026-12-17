import '../../../services/api_client.dart';
import '../../../models.dart'; // We will update models later to clean domain models

class MuseumService {
  final ApiClient _apiClient;

  MuseumService(this._apiClient);

  Future<List<Museum>> fetchMuseums({String lang = 'ar'}) async {
    final response = await _apiClient.get('/api/mobile/museums', queryParams: {'lang': lang});
    final list = _extractList(response);
    return list.map((m) => Museum.fromJson(_normalizeMuseum(m, lang))).toList();
  }

  Future<Museum?> fetchMuseumById(String museumId, {String lang = 'ar'}) async {
    final response = await _apiClient.get('/api/mobile/museums/$museumId', queryParams: {'lang': lang});
    final item = _extractItem(response);
    if (item != null) return Museum.fromJson(_normalizeMuseum(item, lang));
    return null;
  }

  dynamic _extractData(dynamic body) {
    if (body is Map<String, dynamic>) {
      if (body.containsKey('data')) return body['data'];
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

  Map<String, dynamic> _normalizeMuseum(Map<String, dynamic> raw, String lang) {
    final id = raw['id']?.toString() ?? raw['_id']?.toString() ?? '';
    final name = raw['name'];
    final description = raw['description'] ?? '';
    final location = raw['location'] ?? '';
    final thumbnail = raw['thumbnail']?.toString() ?? raw['imageUrl']?.toString() ?? '';
    final images = raw['images'] as List? ?? [];
    
    String getImageUrl(String path) {
      if (path.isEmpty) return 'assets/images/museum_gem.png';
      return path.startsWith('http') ? path : '${ApiClient.baseUrl}$path';
    }

    return {
      'id': id,
      'name': name is Map ? name : {'ar': name.toString(), 'en': name.toString()},
      'description': description is Map ? description : {'ar': description.toString(), 'en': description.toString()},
      'imageUrl': getImageUrl(thumbnail.isNotEmpty ? thumbnail : (images.isNotEmpty ? images.first.toString() : '')),
      'region': location.toString().isEmpty ? 'Cairo' : location.toString().split(' ').first,
      'type': 'museum',
      'location': {'address': {'ar': location.toString(), 'en': location.toString()}, 'googleMapUrl': 'https://maps.google.com/?q=$name'},
      'rating': (raw['rating'] ?? 4.5).toDouble(),
      'opening_hours': raw['opening_hours'] ?? '09:00 AM - 05:00 PM',
      'exhibits_count': raw['exhibits_count'] ?? 0,
      'features': (raw['features'] as List?)?.map((e) => e.toString()).toList() ?? ['wifi', 'cafe', 'audioGuide'],
      'contact_email': raw['contact_email'],
      'contact_phone': raw['contact_phone'],
    };
  }
}
