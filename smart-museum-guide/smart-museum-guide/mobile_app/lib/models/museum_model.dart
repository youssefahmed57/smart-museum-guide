import 'common_models.dart';

class Museum {
  final String id;
  final LocalizedString name;
  final LocalizedString description;
  final String imageUrl;
  final Governorate region;
  final MuseumType type;
  final LocationInfo location;
  final PriceInfo price;
  final double rating;
  final String openingHours;
  final List<String> features;
  final String? contactEmail;
  final String? contactPhone;

  Museum({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.region,
    required this.type,
    required this.location,
    required this.price,
    required this.rating,
    required this.openingHours,
    required this.features,
    this.contactEmail,
    this.contactPhone,
  });

  factory Museum.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString() ?? json['_id']?.toString() ?? '';
    final name = json['name'];
    final description = json['description'] ?? '';
    
    final locationData = json['location'];
    String locationStr = '';
    if (locationData is Map) {
      final address = locationData['address'];
      locationStr = address is Map ? (address['ar']?.toString() ?? address['en']?.toString() ?? '') : address?.toString() ?? '';
    } else {
      locationStr = locationData?.toString() ?? '';
    }

    final thumbnail = json['thumbnail'] ?? json['imageUrl'];
    final exhibitsCount = json['exhibits_count'] ?? 0;
    final openingHours = json['opening_hours'] ?? '09:00 AM - 05:00 PM';
    
    LocalizedString localizedName = name is Map 
        ? LocalizedString(ar: name['ar']?.toString() ?? '', en: name['en']?.toString() ?? '')
        : LocalizedString(ar: name.toString(), en: name.toString());
        
    LocalizedString localizedDescription = description is Map 
        ? LocalizedString(ar: description['ar']?.toString() ?? '', en: description['en']?.toString() ?? '')
        : LocalizedString(ar: description.toString(), en: description.toString());
        
    PriceInfo priceInfo;
    if (json['ticket_price'] != null) {
      final ticketPrice = json['ticket_price'];
      priceInfo = PriceInfo(
        adult: (ticketPrice['adult'] as num?)?.toDouble() ?? (ticketPrice['egyptian'] as num?)?.toDouble() ?? 0.0,
        student: (ticketPrice['student'] as num?)?.toDouble() ?? 0.0,
        currency: const LocalizedString(ar: 'ج.م', en: 'EGP'),
      );
    } else {
      priceInfo = PriceInfo.fromJson(json['price'] ?? {});
    }
    
    final regionVal = json['region']?.toString() ?? locationStr.split(' ').first;
    
    return Museum(
      id: id,
      name: localizedName,
      description: localizedDescription,
      imageUrl: thumbnail?.toString() ?? 'assets/images/museum_gem.png',
      region: _parseGovernorate(regionVal.toLowerCase()),
      type: MuseumType.museum,
      location: locationData is Map 
          ? LocationInfo.fromJson(locationData) 
          : LocationInfo(
              address: LocalizedString(ar: locationStr, en: locationStr),
              googleMapUrl: 'https://www.google.com/maps/search/?api=1&query=$locationStr',
            ),
      price: priceInfo,
      rating: (json['rating'] as num?)?.toDouble() ?? 
              (json['average_rating'] as num?)?.toDouble() ?? 
              (json['avg_rating'] as num?)?.toDouble() ?? 0.0,
      openingHours: openingHours,
      features: (json['features'] as List?)?.map((e) => e.toString()).toList() ?? [],
      contactEmail: json['contact_email']?.toString(),
      contactPhone: json['contact_phone']?.toString(),
    );
  }

  static Governorate _parseGovernorate(String value) {
    switch (value.toLowerCase()) {
      case 'cairo': case 'القاهرة': return Governorate.cairo;
      case 'giza': case 'الجيزة': return Governorate.giza;
      case 'luxor': case 'الأقصر': return Governorate.luxor;
      case 'aswan': case 'أسوان': return Governorate.aswan;
      case 'alexandria': case 'الإسكندرية': return Governorate.alexandria;
      default: return Governorate.cairo;
    }
  }
}
