


import 'package:flutter/material.dart';
import 'services/api_client.dart';

// --- ENUMS & TYPES ---

enum Language { ar, en }
enum Governorate { cairo, giza, luxor, aswan, alexandria }
enum MuseumType { museum, temple, historicalSite }
enum ArtifactCategory { pharaonic, roman, islamic, coptic, modern }
enum TicketStatus { active, used, expired }

// --- MODELS ---

class LocalizedString {
  final String ar;
  final String en;

  const LocalizedString({required this.ar, required this.en});
  
  String get(dynamic lang) {
    if (lang is Language) return lang == Language.ar ? ar : en;
    return lang == 'ar' ? ar : en;
  }

  factory LocalizedString.fromJson(dynamic json) {
    if (json is String) {
      // If it's just a string (not localized), use it for both
      return LocalizedString(ar: json, en: json);
    }
    if (json is Map<String, dynamic>) {
      return LocalizedString(
        ar: json['ar']?.toString() ?? '',
        en: json['en']?.toString() ?? '',
      );
    }
    return const LocalizedString(ar: '', en: '');
  }
}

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

  ImageProvider get imageProvider {
    if (imageUrl.startsWith('http')) {
      return NetworkImage(imageUrl);
    }
    return AssetImage(imageUrl);
  }

  factory Museum.fromJson(Map<String, dynamic> json) {
    // دعم كلا التنسيقين (القديم والجديد)
    final id = json['id']?.toString() ?? json['_id']?.toString() ?? '';
    final name = json['name'];
    final description = json['description'] ?? '';
    
    final locationData = json['location'];
    String locationStr = '';
    if (locationData is Map) {
      final address = locationData['address'];
      if (address is Map) {
        locationStr = address['ar']?.toString() ?? address['en']?.toString() ?? '';
      } else {
        locationStr = address?.toString() ?? '';
      }
    } else {
      locationStr = locationData?.toString() ?? '';
    }

    final thumbnail = json['thumbnail'] ?? json['imageUrl'];
    final exhibitsCount = json['exhibits_count'] ?? 0;
    final openingHours = json['opening_hours'] ?? '09:00 AM - 05:00 PM';
    
    // معالجة الاسم (قد يكون String أو Map)
    LocalizedString localizedName;
    if (name is Map) {
      localizedName = LocalizedString(
        ar: name['ar']?.toString() ?? '',
        en: name['en']?.toString() ?? '',
      );
    } else {
      localizedName = LocalizedString(ar: name.toString(), en: name.toString());
    }
    
    // معالجة الوصف
    LocalizedString localizedDescription;
    if (description is Map) {
      localizedDescription = LocalizedString(
        ar: description['ar']?.toString() ?? '',
        en: description['en']?.toString() ?? '',
      );
    } else {
      localizedDescription = LocalizedString(ar: description.toString(), en: description.toString());
    }
    
    // معالجة السعر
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
      case 'cairo':
      case 'القاهرة':
        return Governorate.cairo;
      case 'giza':
      case 'الجيزة':
        return Governorate.giza;
      case 'luxor':
      case 'الأقصر':
        return Governorate.luxor;
      case 'aswan':
      case 'أسوان':
        return Governorate.aswan;
      case 'alexandria':
      case 'الإسكندرية':
        return Governorate.alexandria;
      default:
        return Governorate.cairo;
    }
  }

  static MuseumType _parseMuseumType(String value) {
    switch (value.toLowerCase()) {
      case 'museum': return MuseumType.museum;
      case 'temple': return MuseumType.temple;
      case 'historicalsite': return MuseumType.historicalSite;
      default: return MuseumType.museum;
    }
  }
}

class Visitor {
  final String id;
  final String name;
  final String? email;
  final String? phone;
  final String languagePreference;
  final DateTime? createdAt;

  Visitor({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    required this.languagePreference,
    this.createdAt,
  });

  factory Visitor.fromJson(Map<String, dynamic> json) {
    return Visitor(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString(),
      phone: json['phone']?.toString(),
      languagePreference: json['language_preference']?.toString() ?? 'ar',
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
    );
  }
}

class LocationInfo {
  final LocalizedString address;
  final String googleMapUrl;

  LocationInfo({required this.address, required this.googleMapUrl});

  factory LocationInfo.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      return LocationInfo(
        address: LocalizedString.fromJson(json['address'] ?? ''),
        googleMapUrl: json['googleMapUrl']?.toString() ?? '',
      );
    }
    return LocationInfo(
      address: const LocalizedString(ar: '', en: ''),
      googleMapUrl: '',
    );
  }
}

class PriceInfo {
  final double adult;
  final double student;
  final LocalizedString currency;

  PriceInfo({required this.adult, required this.student, required this.currency});

  factory PriceInfo.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      return PriceInfo(
        adult: (json['adult'] as num?)?.toDouble() ?? 0.0,
        student: (json['student'] as num?)?.toDouble() ?? 0.0,
        currency: LocalizedString.fromJson(json['currency'] ?? 'EGP'),
      );
    }
    return PriceInfo(
      adult: 0.0,
      student: 0.0,
      currency: const LocalizedString(ar: 'ج.م', en: 'EGP'),
    );
  }
}

class Quiz {
  final LocalizedString question;
  final List<String> optionsAr;
  final List<String> optionsEn;
  final int correctIndex;

  Quiz({
    required this.question,
    required this.optionsAr,
    required this.optionsEn,
    required this.correctIndex,
  });

  factory Quiz.fromJson(Map<String, dynamic> json) {
    return Quiz(
      question: LocalizedString.fromJson(json['question'] ?? ''),
      optionsAr: (json['optionsAr'] as List?)?.map((e) => e.toString()).toList() ?? [],
      optionsEn: (json['optionsEn'] as List?)?.map((e) => e.toString()).toList() ?? [],
      correctIndex: json['correctIndex'] as int? ?? 0,
    );
  }
}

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

  ImageProvider get imageProvider {
    if (images.isNotEmpty) {
      final img = images.first;
      if (img.startsWith('http')) {
        return NetworkImage(img);
      }
      return AssetImage(img);
    }
    return const AssetImage('assets/images/museum_gem.png');
  }

  factory Artifact.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString() ?? json['_id']?.toString() ?? '';
    final museumId = json['museum_id']?.toString() ?? json['museumId']?.toString() ?? '';
    final museumName = json['museum_name']?.toString() ?? '';
    final name = json['name'];
    final description = json['description'] ?? '';
    final nameAr = json['name_ar']?.toString();
    final descriptionAr = json['description_ar']?.toString();
    final photosList = json['images'] as List? ?? json['photos'] as List?;
    List<String> photos = [];
    if (photosList != null && photosList.isNotEmpty) {
      photos = photosList.map((e) => e.toString()).toList();
    } else {
      final singleImage = json['image']?.toString() ?? json['imageUrl']?.toString() ?? json['image_url']?.toString();
      if (singleImage != null && singleImage.isNotEmpty) {
        photos = [singleImage];
      }
    }
    final audioUrl = json['audio_url']?.toString();
    final location = json['location']?.toString();
    final isFavorite = json['is_favorite'] ?? false;
    
    LocalizedString localizedName;
    if (name is Map) {
      localizedName = LocalizedString(
        ar: name['ar']?.toString() ?? '',
        en: name['en']?.toString() ?? '',
      );
    } else {
      localizedName = LocalizedString(
        ar: nameAr ?? name.toString(),
        en: name.toString(),
      );
    }
    
    LocalizedString localizedDescription;
    if (description is Map) {
      localizedDescription = LocalizedString(
        ar: description['ar']?.toString() ?? '',
        en: description['en']?.toString() ?? '',
      );
    } else {
      localizedDescription = LocalizedString(
        ar: descriptionAr ?? description.toString(),
        en: description.toString(),
      );
    }
    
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
      nfcTagId: json['nfc_id']?.toString() ?? json['beacon_id']?.toString() ?? json['nfcTagId']?.toString() ?? json['nfc_tag_id']?.toString(),
      locationInMuseum: location ?? json['locationInMuseum']?.toString(),
      isFavorite: isFavorite,
    );
  }


  static ArtifactCategory _parseCategory(String value) {
    switch (value.toLowerCase()) {
      case 'pharaonic': return ArtifactCategory.pharaonic;
      case 'roman': return ArtifactCategory.roman;
      case 'islamic': return ArtifactCategory.islamic;
      case 'coptic': return ArtifactCategory.coptic;
      case 'modern': return ArtifactCategory.modern;
      default: return ArtifactCategory.pharaonic;
    }
  }
}

class Ticket {
  final String id;
  final String userId;
  final String museumId;
  final LocalizedString museumName;
  final DateTime date;
  final TicketStatus status;
  final String qrCodeData;

  Ticket({
    required this.id,
    required this.userId,
    required this.museumId,
    required this.museumName,
    required this.date,
    required this.status,
    required this.qrCodeData,
  });
}

class Review {
  final String id;
  final String userId;
  final String targetId;
  final double rating;
  final String comment;
  final DateTime date;

  Review({
    required this.id,
    required this.userId,
    required this.targetId,
    required this.rating,
    required this.comment,
    required this.date,
  });
}

class User {
  final String id;
  final String name;
  final String email;
  final String password;
  final String? phoneNumber;
  final List<Ticket> tickets;
  final List<String> favorites;
  final List<String> visitHistory;
  final List<Review> reviews;
  final int points;
  final String level;
  final DateTime joinedDate;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    this.phoneNumber,
    required this.tickets,
    required this.favorites,
    required this.visitHistory,
    required this.reviews,
    required this.points,
    required this.level,
    required this.joinedDate,
  });
  
  User copyWith({
    String? name,
    List<Ticket>? tickets,
    List<String>? favorites,
    int? points,
    String? level,
  }) {
    return User(
      id: id,
      name: name ?? this.name,
      email: email,
      password: password,
      phoneNumber: phoneNumber,
      tickets: tickets ?? this.tickets,
      favorites: favorites ?? this.favorites,
      visitHistory: visitHistory,
      reviews: reviews,
      points: points ?? this.points,
      level: level ?? this.level,
      joinedDate: joinedDate,
    );
  }
}

class ChatMessage {
  final String id;
  final String role; // 'user' or 'model'
  final String text;
  final DateTime timestamp;

  ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    required this.timestamp,
  });
}
class TicketType {
  final String id;
  final String name;
  final double price;
  final String? description;
  final String type;

  TicketType({
    required this.id,
    required dynamic name,
    required this.price,
    this.description,
    String? type,
  })  : type = type ?? id,
        name = name is String
            ? name
            : (name is LocalizedString
                ? name.ar
                : (name is dynamic ? name.ar.toString() : name.toString()));

  factory TicketType.fromJson(Map<String, dynamic> json) {
    // التحقق من المعرف (id أو _id)
    final id = json['id']?.toString() ?? json['_id']?.toString() ?? json['type']?.toString() ?? '';
    
    String name = '';
    final nameJson = json['name'] ?? json['type'] ?? json['ticket_name'];
    if (nameJson is Map) {
      name = nameJson['ar']?.toString() ?? nameJson['en']?.toString() ?? '';
    } else {
      name = nameJson?.toString() ?? '';
    }
    
    // إذا كان الاسم فارغاً، نحاول استخدام الـ id كاسم (لأغراض العرض فقط)
    if (name.isEmpty && id.isNotEmpty) {
      name = id;
    }

    return TicketType(
      id: id,
      name: name,
      price: (json['price'] as num?)?.toDouble() ?? (json['amount'] as num?)?.toDouble() ?? 0.0,
      description: json['description']?.toString(),
      type: json['type']?.toString(),
    );
  }
}

class TimeSlot {
  final String id;
  final String originalId;
  final String startTime;
  final String endTime;
  final int capacity;
  final int bookedCount;
  final bool isAvailable;
  final double priceMultiplier;

  TimeSlot({
    required this.id,
    String? originalId,
    String? startTime,
    String? endTime,
    int? capacity,
    int? bookedCount,
    bool? isAvailable,
    this.priceMultiplier = 1.0,
    String? timeString,
    int? availableCapacity,
  })  : originalId = originalId ?? id,
        startTime = startTime ?? timeString ?? '',
        endTime = endTime ?? '',
        capacity = capacity ?? availableCapacity ?? 0,
        bookedCount = bookedCount ?? 0,
        isAvailable = isAvailable ?? true;

  // ✅ getter يحسب الأماكن المتاحة
  int get availableSpots => capacity - bookedCount;

  String get timeRange => '$startTime${endTime.isNotEmpty ? " - $endTime" : ""}';
  String get timeString => startTime;
  int get availableCapacity => capacity - bookedCount;

  factory TimeSlot.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString() ?? json['_id']?.toString() ?? '';
    return TimeSlot(
      id: id,
      originalId: json['original_id']?.toString() ?? json['originalId']?.toString() ?? id,
      startTime: json['start_time']?.toString() ?? json['startTime']?.toString() ?? '',
      endTime: json['end_time']?.toString() ?? json['endTime']?.toString() ?? '',
      capacity: (json['capacity'] as num?)?.toInt() ?? 0,
      bookedCount: (json['booked_count'] as num?)?.toInt() ?? 0,
      isAvailable: json['is_available'] ?? json['available'] ?? true,
      priceMultiplier: (json['price_multiplier'] as num?)?.toDouble() ?? 
                       (json['multiplier'] as num?)?.toDouble() ?? 1.0,
    );
  }
}

class Booking {
  final String id;
  final String museumId;
  final String museumName;
  final String ticketType;
  final String slotId;
  final int visitorCount;
  final double totalPrice;
  final String bookingDate;
  final String bookingTime;
  final String status;
  final String? qrCode;

  Booking({
    required this.id,
    required this.museumId,
    required this.museumName,
    required this.ticketType,
    required this.slotId,
    required this.visitorCount,
    required this.totalPrice,
    required this.bookingDate,
    required this.bookingTime,
    required this.status,
    this.qrCode,
  });

  bool get isConfirmed => status == 'confirmed';
  bool get isCancelled => status == 'cancelled';
  bool get isUsed => status == 'used';

  TicketStatus get ticketStatus {
    switch (status.toLowerCase()) {
      case 'used':
      case 'checked_in':
        return TicketStatus.used;
      case 'cancelled':
      case 'expired':
        return TicketStatus.expired;
      case 'confirmed':
      case 'active':
      default:
        return TicketStatus.active;
    }
  }

  String get slotTime => bookingTime;

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      museumId: json['museum_id']?.toString() ?? '',
      museumName: json['museum_name']?.toString() ?? '',
      ticketType: json['ticket_type']?.toString() ?? '',
      slotId: json['slot_id']?.toString() ?? '',
      visitorCount: (json['visitor_count'] as num?)?.toInt() ?? 1,
      totalPrice: (json['total_price'] as num?)?.toDouble() ?? 0.0,
      bookingDate: json['booking_date']?.toString() ?? '',
      bookingTime: json['booking_time']?.toString() ?? '',
      status: json['status']?.toString() ?? 'confirmed',
      qrCode: json['qr_code']?.toString(),
    );
  }
}
