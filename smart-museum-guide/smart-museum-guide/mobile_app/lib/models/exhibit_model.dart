import 'common_models.dart';
import '../services/api_client.dart';

class Artifact {
  final String id;
  final String museumId;
  final String museumName;
  final LocalizedString name;
  final LocalizedString description;
  final List<String> images;
  final String? videoUrl;
  final ArtifactCategory category;
  final LocalizedString? history;
  final Quiz? quiz;
  final String? nfcTagId;
  final String? locationInMuseum;
  bool isFavorite;

  Artifact({
    required this.id,
    required this.museumId,
    required this.museumName,
    required this.name,
    required this.description,
    required this.images,
    this.videoUrl,
    required this.category,
    this.history,
    this.quiz,
    this.nfcTagId,
    this.locationInMuseum,
    this.isFavorite = false,
  });

  factory Artifact.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString() ?? json['_id']?.toString() ?? '';
    final museumId = json['museum_id']?.toString() ?? json['museumId']?.toString() ?? '';
    final museumName = json['museum_name']?.toString() ?? '';
    final name = json['name'];
    final description = json['description'] ?? '';
    final nameAr = json['name_ar']?.toString();
    final descriptionAr = json['description_ar']?.toString();
    final photos = (json['images'] as List?)?.map((e) => e.toString()).toList() ?? 
                   (json['photos'] as List?)?.map((e) => e.toString()).toList() ?? [];
    final location = json['location']?.toString();
    final isFavorite = json['is_favorite'] ?? false;
    
    LocalizedString localizedName = name is Map 
        ? LocalizedString(ar: name['ar']?.toString() ?? '', en: name['en']?.toString() ?? '')
        : LocalizedString(ar: nameAr ?? name.toString(), en: name.toString());
        
    LocalizedString localizedDescription = description is Map 
        ? LocalizedString(ar: description['ar']?.toString() ?? '', en: description['en']?.toString() ?? '')
        : LocalizedString(ar: descriptionAr ?? description.toString(), en: description.toString());
        
    return Artifact(
      id: id,
      museumId: museumId,
      museumName: museumName,
      name: localizedName,
      description: localizedDescription,
      images: photos.map((p) => p.startsWith('http') ? p : '${ApiClient.baseUrl}$p').toList(),
      videoUrl: null,
      category: ArtifactCategory.pharaonic,
      history: null,
      quiz: null,
      nfcTagId: json['nfc_id']?.toString() ?? json['beacon_id']?.toString() ?? json['nfc_tag_id']?.toString() ?? json['nfcTagId']?.toString(),
      locationInMuseum: location,
      isFavorite: isFavorite,
    );
  }
}
