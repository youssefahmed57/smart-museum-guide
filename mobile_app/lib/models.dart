
import 'package:flutter/material.dart';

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
  
  String get(Language lang) => lang == Language.ar ? ar : en;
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
  });
}

class LocationInfo {
  final LocalizedString address;
  final String googleMapUrl;

  LocationInfo({required this.address, required this.googleMapUrl});
}

class PriceInfo {
  final double adult;
  final double student;
  final LocalizedString currency;

  PriceInfo({required this.adult, required this.student, required this.currency});
}

class Quiz {
  final LocalizedString question;
  // final LocalizedString options; // Removed
  // Let's make it simple: List<String> for options in localization is tricky if internal structure varies.
  // We'll wrap lists.
  final List<String> optionsAr;
  final List<String> optionsEn;
  final int correctIndex;

  Quiz({
    required this.question,
    required this.optionsAr,
    required this.optionsEn,
    required this.correctIndex,
  });
}

class Artifact {
  final String id;
  final String museumId;
  final LocalizedString name;
  final LocalizedString description;
  final List<String> images;
  final String? videoUrl;
  final ArtifactCategory category;
  final LocalizedString? history;
  final Quiz? quiz;

  Artifact({
    required this.id,
    required this.museumId,
    required this.name,
    required this.description,
    required this.images,
    this.videoUrl,
    required this.category,
    this.history,
    this.quiz,
  });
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
