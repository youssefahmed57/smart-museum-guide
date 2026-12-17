import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';
import '../../../../models.dart';
import '../../../../services/api_client.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final ApiClient _apiClient;
  
  bool _isLoading = false;
  String? _errorMessage;
  Visitor? _currentUser;
  bool _isLoggedIn = false;

  AuthProvider(this._authService, this._apiClient);

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Visitor? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;

  Future<void> checkSession() async {
    // Basic init checking
    await _apiClient.init();
    // Assuming the user is logged in if we have a token for now, 
    // ideally we fetch /api/mobile/visitor/me to get the Visitor model
    // For now we set it to true if token exists
    // _isLoggedIn = _apiClient.hasToken;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      final result = await _authService.login(email: email, password: password);
      if (result['access_token'] != null) {
        _isLoggedIn = true;
        // Construct basic user from login result if needed
        // _currentUser = Visitor.fromJson(result['visitor']); 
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

  Future<bool> register(String name, String email, String phone, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      final result = await _authService.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
      );
      if (result['access_token'] != null) {
        _isLoggedIn = true;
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
    await _authService.logout();
    _isLoggedIn = false;
    _currentUser = null;
    notifyListeners();
  }
}
