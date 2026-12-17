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

class User {
  final String id;
  final String name;
  final String email;
  final String password;
  final List<String> tickets;
  final List<String> favorites;
  final List<String> visitHistory;
  final List<String> reviews;
  final int points;
  final String level;
  final DateTime joinedDate;
  final String? phoneNumber;
  final String? avatarUrl;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.tickets,
    required this.favorites,
    required this.visitHistory,
    required this.reviews,
    required this.points,
    required this.level,
    required this.joinedDate,
    this.phoneNumber,
    this.avatarUrl,
  });
}
