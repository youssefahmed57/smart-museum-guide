import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../models.dart';

class AppProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Museum> _museums = [];
  List<Artifact> _artifacts = []; // Added artifacts
  bool _isLoading = false;
  String? _errorMessage;
  String? _activeMuseumId; // Added activeMuseumId
  ThemeMode _themeMode = ThemeMode.dark; // Added themeMode
  Booking? _lastBooking; // ✅ لتخزين بيانات آخر حجز
  List<Booking> _myBookings = []; // ✅ قائمة بجميع حجوزات المستخدم
  bool _isInMuseum = false; // ✅ حالة التواجد داخل المتحف
  bool _isTourActive = false; // ✅ حالة تفعيل الجولة الإرشادية
  final Set<String> _visitedArtifactIds = {}; // Track visited artifacts during tour
  int _xp = 1250; // Added for gamification
  int _streak = 3; // Added for gamification
  Offset _userPosition = const Offset(0.2, 0.8); // Simulated position

  // Getters
  List<Museum> get museums => _museums;
  List<Artifact> get artifacts => _artifacts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Language get language => Language.ar;
  bool get isLoggedIn => _apiService.isLoggedIn;
  String? get visitorId => _apiService.visitorId;
  String? get activeMuseumId => _activeMuseumId;
  ThemeMode get themeMode => _themeMode;
  ApiService get apiService => _apiService;
  Booking? get lastBooking => _lastBooking; // ✅ جلب بيانات آخر حجز
  List<Booking> get myBookings => _myBookings; // ✅ جلب جميع الحجوزات
  bool get isInMuseum => _isInMuseum;
  bool get isTourActive => _isTourActive;
  Set<String> get visitedArtifactIds => _visitedArtifactIds;
  int get xp => _xp;
  int get streak => _streak;
  Offset get userPosition => _userPosition;
  
  // Mock currentUser for now
  User? get currentUser => isLoggedIn ? User(
      id: visitorId ?? 'user1',
      name: 'Visitor',
      email: 'visitor@example.com',
      password: '',
      tickets: [],
      favorites: [],
      visitHistory: [],
      reviews: [],
      points: 100,
      level: 'Gold',
      joinedDate: DateTime.now()
  ) : null;

  // Initialize
  Future<void> initialize() async {
    await _apiService.loadSavedTokens();
    final prefs = await SharedPreferences.getInstance();
    
    // Load local state first for immediate UI responsiveness
    _isInMuseum = prefs.getBool('is_in_museum') ?? false;
    _isTourActive = prefs.getBool('is_tour_active') ?? _isInMuseum;

    // Load museums and exhibits
    await loadMuseums();
    if (isLoggedIn) {
      await fetchMyBookings();
    }
    
    // If logged in, verify session state with the server
    if (isLoggedIn) {
      try {
        final result = await _apiService.verifySession();
        if (result != null) {
          _isInMuseum = result['is_in_museum'] ?? false;
          _isTourActive = result['is_tour_active'] ?? false;
          // Sync back to SharedPreferences
          await prefs.setBool('is_in_museum', _isInMuseum);
          await prefs.setBool('is_tour_active', _isTourActive);
        }

      } catch (e) {
        print('⚠️ [AppProvider] Session verification failed: $e');
        if (e.toString().contains('UNAUTHORIZED') || e.toString().contains('401')) {
          print('🔐 [AppProvider] Token expired during initialization, logging out...');
          await logout();
        }
      }
    }
    
    notifyListeners();
  }

  // Load Museums
  Future<void> loadMuseums() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      _museums = await _apiService.fetchMuseums(lang: 'ar');
      // Mock loading artifacts for now or fetch them
      _artifacts = await _apiService.fetchExhibits(lang: 'ar');
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Auth Methods
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      final result = await _apiService.login(email: email, password: password);
      if (result != null) {
        await loadMuseums();
        await fetchMyBookings();
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fixed signature to match register_screen.dart usage
  Future<bool> register(String name, String email, String phone, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      final result = await _apiService.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
        languagePreference: 'ar',
      );
      if (result != null) {
        await loadMuseums();
        await fetchMyBookings();
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _apiService.logout();
    _activeMuseumId = null;
    _lastBooking = null; // ✅ مسح بيانات الحجز لضمان الخصوصية
    _isInMuseum = false;
    _isTourActive = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('is_in_museum');
    notifyListeners();
  }

  // Session State Methods
  Future<void> setIsInMuseum(bool value) async {
    _isInMuseum = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_in_museum', value);
    notifyListeners();
  }

  Future<void> setIsTourActive(bool value) async {
    _isTourActive = value;
    if (!value) _visitedArtifactIds.clear(); // Reset on end tour
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_tour_active', value);
    notifyListeners();
  }

  void markArtifactVisited(String artifactId) {
    if (_isTourActive && !_visitedArtifactIds.contains(artifactId)) {
      _visitedArtifactIds.add(artifactId);
      _xp += 50; // Basic reward
      notifyListeners();
    }
  }

  Future<void> completeMission(String missionId, {int xpReward = 150}) async {
    if (!_visitedArtifactIds.contains(missionId)) {
      _visitedArtifactIds.add(missionId);
      _xp += xpReward;
      _streak += 1; // Increment streak per mission
      notifyListeners();
    }
  }

  void updateUserPosition(Offset newPos) {
    _userPosition = newPos;
    notifyListeners();
  }


  // Polling Status
  Future<String?> pollTicketStatus(String bookingId) async {
    try {
      print('🌐 [AppProvider] Polling API for booking $bookingId...');
      final result = await _apiService.checkTicketStatus(bookingId);
      if (result != null) {
        final String status = result['status'] ?? 'confirmed';
        print('✅ [AppProvider] Received status: $status');
        if (status == 'checked_in' || status == 'used') {
          print('🏟️ [AppProvider] Setting isInMuseum = true');
          await setIsInMuseum(true);
        }
        return status;
      } else {
        print('⚠️ [AppProvider] Polling result was null');
      }
    } catch (e) {
      print('❌ [AppProvider] Polling error: $e');
    }
    return null;
  }

  // Booking Methods
  Future<List<TicketType>> fetchMuseumTickets(String museumId) async {
    return await _apiService.getMuseumTickets(museumId);
  }

  Future<List<TimeSlot>> fetchMuseumSlots(String museumId, String date) async {
    return await _apiService.getMuseumSlots(museumId, date);
  }

  // ✅ جلب جميع حجوزات المستخدم
  Future<void> fetchMyBookings() async {
    if (!isLoggedIn) {
      print('⚠️ [AppProvider] Skipping fetchMyBookings: User not logged in');
      _myBookings = [];
      notifyListeners();
      return;
    }
    
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final bookings = await _apiService.getMyBookings();
      _myBookings = bookings;
      print('✅ [AppProvider] Fetched ${bookings.length} bookings');
    } catch (e) {
      print('❌ [AppProvider] Error fetching bookings: $e');
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> bookTicket({
    required String museumId,
    required String ticketType,
    required String slotId,
    required String originalSlotId,
    required String bookingDate,
    int visitorCount = 1,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      print('🏹 [AppProvider] Attempting to book for museum: $museumId');
      final result = await _apiService.createBooking(
        museumId: museumId,
        ticketType: ticketType,
        slotId: slotId,
        originalSlotId: originalSlotId,
        bookingDate: bookingDate,
        visitorCount: visitorCount,
      );
      
      if (result != null) {
        print('✅ [AppProvider] Booking successful!');
        
        // ✅ تخزين معلومات الحجز للاستخدام في صفحة النجاح
        // ملاحظة: الـ result يحتوي على التنسيق المباشر للحجز من الـ backend
        if (result.containsKey('booking')) {
          final bookingData = result['booking'] as Map<String, dynamic>;
          // إضافة الـ qr_code للكائن إذا كان موجوداً في الـ result الرئيسي
          if (result.containsKey('qr_code')) {
            bookingData['qr_code'] = result['qr_code'];
          }
          _lastBooking = Booking.fromJson(bookingData);
        } else {
          // محاولة استنتاج الحجز مباشرة إذا لم يكن هناك مفتاح 'booking'
          _lastBooking = Booking.fromJson(result);
        }
        
        _activeMuseumId = museumId; 
        return true;
      } else {
        print('❌ [AppProvider] Booking failed (API returned null)');
        _errorMessage = "Could not complete booking. Please check your connection or login status.";
        return false;
      }
    } catch (e) {
      print('❌ [AppProvider] Exception during booking: $e');
      if (e.toString().contains('UNAUTHORIZED') || e.toString().contains('401')) {
        _errorMessage = "Session expired. Please login again.";
        await logout(); // ✅ تسجيل الخروج تلقائياً عند انتهاء التوكن
      } else {
        _errorMessage = "Booking failed: ${e.toString()}";
      }
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Logic for hasBookingForMuseum
  Future<bool> hasBookingForMuseum(String museumId) async {
    // In a real app, check active bookings from API
    final bookings = await _apiService.getMyBookings(status: 'confirmed');
    return bookings.any((b) => b.museumId == museumId);
  }

  // Points and Favorites
  void addPoints(int points) {
    // Mock local points update
    notifyListeners();
  }

  bool isFavorite(String artifactId) {
    return _artifacts.any((a) => a.id == artifactId && a.isFavorite);
  }

  Future<void> toggleFavorite(String artifactId) async {
    try {
      final artifactIndex = _artifacts.indexWhere((a) => a.id == artifactId);
      if (artifactIndex == -1) return; // Silent return if not found (e.g. dummy artifact)
      
      final artifact = _artifacts[artifactIndex];
      bool success;
      if (artifact.isFavorite) {
        success = await _apiService.removeFavorite(artifactId);
      } else {
        success = await _apiService.addFavorite(artifactId);
      }
      
      if (success) {
        artifact.isFavorite = !artifact.isFavorite;
        notifyListeners();
      }
    } catch (e) {
      print('❌ Error toggling favorite: $e');
    }
  }

  // Theme Management
  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }



  // Translation Helper
  String t(String key) {
    final translations = {
      'welcome': 'مرحباً بك',
      'login': 'تسجيل الدخول',
      'register': 'تسجيل جديد',
      'email': 'البريد الإلكتروني',
      'password': 'كلمة المرور',
      'forgotPassword': 'نسيت كلمة المرور؟',
      'noAccount': 'ليس لديك حساب؟',
      'categories': 'الأقسام',
      'home': 'الرئيسية',
      'museums': 'المتاحف',
      'profile': 'الملف الشخصي',
      'nfc': 'الماسح الضوئي',
      'plan': 'المخطط',
    };
    return translations[key] ?? key;
  }
}