import '../../../services/api_client.dart';
import '../../../models.dart';

class BookingService {
  final ApiClient _apiClient;

  BookingService(this._apiClient);

  Future<List<TicketType>> getMuseumTickets(String museumId) async {
    final response = await _apiClient.get('/api/mobile/museums/$museumId/tickets');
    final data = _extractData(response);
    final List ticketTypes = data['ticket_types'] ?? [];
    return ticketTypes.map((t) => TicketType.fromJson(t)).toList();
  }

  Future<List<TimeSlot>> getMuseumSlots(String museumId, String date) async {
    final response = await _apiClient.get('/api/mobile/museums/$museumId/slots', queryParams: {'date': date});
    final data = _extractData(response);
    final List timeSlots = data['time_slots'] ?? [];
    return timeSlots.map((s) => TimeSlot.fromJson(s)).toList();
  }

  Future<Booking?> createBooking({
    required String museumId,
    required String ticketType,
    required String slotId,
    required String originalSlotId,
    required String bookingDate,
    required String? visitorId,
    int visitorCount = 1,
  }) async {
    final body = {
      'museum_id': museumId,
      'ticket_type': ticketType,
      'slot_id': slotId,
      'original_slot_id': originalSlotId,
      'visitor_count': visitorCount,
      'booking_date': bookingDate,
      'visitor_id': visitorId,
    };
    
    final response = await _apiClient.post('/api/mobile/bookings', withAuth: true, body: body);
    if (response != null) {
      final data = _extractData(response);
      Map<String, dynamic> bookingData;
      if (data.containsKey('booking')) {
        bookingData = data['booking'] as Map<String, dynamic>;
        if (data.containsKey('qr_code')) {
          bookingData['qr_code'] = data['qr_code'];
        }
      } else {
        bookingData = data;
      }
      return Booking.fromJson(bookingData);
    }
    return null;
  }

  Future<List<Booking>> getMyBookings({String? status}) async {
    final params = status != null ? {'status': status} : null;
    final response = await _apiClient.get('/api/mobile/bookings', withAuth: true, queryParams: params);
    if (response != null) {
      final data = _extractData(response);
      final List bookings = data['bookings'] ?? [];
      return bookings.map((b) => Booking.fromJson(b)).toList();
    }
    return [];
  }

  Future<Map<String, dynamic>?> checkTicketStatus(String bookingId) async {
    return await _apiClient.get('/api/mobile/bookings/$bookingId/status', withAuth: true);
  }

  dynamic _extractData(dynamic body) {
    if (body is Map<String, dynamic>) {
      if (body.containsKey('data')) return body['data'];
      return body;
    }
    return body;
  }
}
