import 'package:flutter/foundation.dart';
import '../services/museum_service.dart';
import '../../../../models.dart';

class MuseumProvider extends ChangeNotifier {
  final MuseumService _museumService;
  
  bool _isLoading = false;
  String? _errorMessage;
  List<Museum> _museums = [];
  Museum? _activeMuseum;

  MuseumProvider(this._museumService);

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Museum> get museums => _museums;
  Museum? get activeMuseum => _activeMuseum;

  List<Museum> get featuredMuseums => _museums.take(3).toList();

  Future<void> loadMuseums({String lang = 'ar'}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _museums = await _museumService.fetchMuseums(lang: lang);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setActiveMuseum(Museum museum) {
    _activeMuseum = museum;
    notifyListeners();
  }
}
