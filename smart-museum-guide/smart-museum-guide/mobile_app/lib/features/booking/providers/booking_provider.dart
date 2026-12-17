import 'package:flutter/foundation.dart';
import '../services/booking_service.dart';
import '../../../../models.dart';

class BookingProvider extends ChangeNotifier {
  final BookingService _bookingService;
  
  bool _isLoading = false;
  String? _errorMessage;
  List<Booking> _myBookings = [];
  Booking? _latestActiveBooking;

  BookingProvider(this._bookingService);

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Booking> get myBookings => _myBookings;
  Booking? get latestActiveBooking => _latestActiveBooking;

  Future<void> fetchMyBookings() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _myBookings = await _bookingService.getMyBookings();
      // Find the most recent active booking for the home screen
      try {
        _latestActiveBooking = _myBookings.firstWhere(
          (b) => b.ticketStatus == TicketStatus.active,
        );
      } catch (_) {
        _latestActiveBooking = null; // No active booking found
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
