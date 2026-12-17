import 'common_models.dart';

class TicketType {
  final String id;
  final LocalizedString name;
  final String type;
  final double price;

  TicketType({required this.id, required this.name, required this.type, required this.price});

  factory TicketType.fromJson(Map<String, dynamic> json) {
    return TicketType(
      id: json['id']?.toString() ?? '',
      name: LocalizedString.fromJson(json['name'] ?? ''),
      type: json['type']?.toString() ?? 'adult',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class TimeSlot {
  final String id;
  final String timeString;
  final int availableCapacity;
  final double priceMultiplier;

  TimeSlot({
    required this.id,
    required this.timeString,
    required this.availableCapacity,
    this.priceMultiplier = 1.0,
  });

  factory TimeSlot.fromJson(Map<String, dynamic> json) {
    return TimeSlot(
      id: json['id']?.toString() ?? '',
      timeString: json['time_string']?.toString() ?? '',
      availableCapacity: json['available_capacity'] as int? ?? 0,
      priceMultiplier: (json['price_multiplier'] as num?)?.toDouble() ?? 1.0,
    );
  }
}

class Booking {
  final String id;
  final String museumId;
  final String museumName;
  final String museumImage;
  final String ticketType;
  final String slotTime;
  final int visitorCount;
  final double totalPrice;
  final String bookingDate;
  final String qrCode;
  String status;

  Booking({
    required this.id,
    required this.museumId,
    required this.museumName,
    required this.museumImage,
    required this.ticketType,
    required this.slotTime,
    required this.visitorCount,
    required this.totalPrice,
    required this.bookingDate,
    required this.qrCode,
    required this.status,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    final statusStr = json['status']?.toString().toLowerCase() ?? 'confirmed';
    
    return Booking(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      museumId: json['museum_id']?.toString() ?? '',
      museumName: json['museum_name']?.toString() ?? 'Grand Egyptian Museum',
      museumImage: json['museum_image']?.toString() ?? 'assets/images/museum_gem.png',
      ticketType: json['ticket_type']?.toString() ?? 'Adult',
      slotTime: json['slot_time']?.toString() ?? '10:00 AM',
      visitorCount: json['visitor_count'] as int? ?? 1,
      totalPrice: (json['total_price'] as num?)?.toDouble() ?? 100.0,
      bookingDate: json['booking_date']?.toString() ?? DateTime.now().toIso8601String(),
      qrCode: json['qr_code']?.toString() ?? '',
      status: statusStr,
    );
  }

  TicketStatus get ticketStatus {
    switch (status) {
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
}
