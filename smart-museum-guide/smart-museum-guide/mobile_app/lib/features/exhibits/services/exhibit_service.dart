import '../../../services/api_client.dart';
import '../../../models.dart'; 

class ExhibitService {
  final ApiClient _apiClient;

  ExhibitService(this._apiClient);

  Future<List<Artifact>> fetchExhibits({String? museumId, String lang = 'ar'}) async {
    final params = {'lang': lang, if (museumId != null) 'museum_id': museumId};
    final response = await _apiClient.get('/api/mobile/exhibits', queryParams: params);
    final list = _extractList(response);
    return list.map((m) => Artifact.fromJson(_normalizeExhibit(m, lang))).toList();
  }

  Future<Artifact?> fetchExhibitById(String exhibitId, {String lang = 'ar'}) async {
    final response = await _apiClient.get('/api/mobile/exhibits/$exhibitId', queryParams: {'lang': lang});
    final item = _extractItem(response);
    if (item != null) return Artifact.fromJson(_normalizeExhibit(item, lang));
    return null;
  }

  Future<String?> getExhibitAudio(String exhibitId) async {
    final response = await _apiClient.get('/api/mobile/exhibits/$exhibitId/audio');
    final data = _extractData(response);
    final audioUrl = data['audio_url'] ?? data['data']?['audio_url'];
    return audioUrl != null ? '${ApiClient.baseUrl}$audioUrl' : null;
  }

  Future<bool> toggleFavorite(String exhibitId, bool isCurrentlyFavorite) async {
    if (isCurrentlyFavorite) {
      final response = await _apiClient.delete('/api/mobile/favorites/$exhibitId', withAuth: true);
      return response != null;
    } else {
      final response = await _apiClient.post('/api/mobile/favorites/$exhibitId', withAuth: true);
      return response != null;
    }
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
      'images': photos.map((p) => p.startsWith('http') ? p : '${ApiClient.baseUrl}$p').toList(),
      'thumbnail': thumbnail != null ? (thumbnail.startsWith('http') ? thumbnail : '${ApiClient.baseUrl}$thumbnail') : null,
      'audioUrl': raw['audio_url'] != null ? (raw['audio_url'].toString().startsWith('http') ? raw['audio_url'] : '${ApiClient.baseUrl}${raw['audio_url']}') : null,
      'locationInMuseum': raw['location']?.toString() ?? '',
      'category': 'artifact',
      'isFavorite': raw['is_favorite'] ?? false,
    };
  }
}
