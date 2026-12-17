enum Language { ar, en }
enum Governorate { cairo, giza, luxor, aswan, alexandria }
enum MuseumType { museum, temple, historicalSite }
enum ArtifactCategory { pharaonic, roman, islamic, coptic, modern }
enum TicketStatus { active, used, expired }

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
