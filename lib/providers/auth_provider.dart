import 'package:flutter/foundation.dart';
import 'package:unimate_app/data/repositories/auth_repository.dart';
import 'package:unimate_app/models/user.dart';
//holds the app screen states and data
class AuthProvider with ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();

  //_ private variable
  User? _user;
  bool _isLoading = false;
  String? _errorMessage;

  //getters
  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners(); //loading has started

    try {
      _user = await _authRepository.login(email, password);
      return true;
    } catch(e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners(); //loading has finished, rebuild again
    }
  }

  Future<bool> register(String name, String email, String password, String confirmPassword) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners(); //loading has started

    try {
      _user = await _authRepository.register(name, email, password,confirmPassword);
      return true;
    } catch(e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners(); //loading has finished, rebuild again
    }
  }


  Future<bool> logout() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners(); //loading has started

    try {
      await _authRepository.logout();
      _user = null;
      return true;
    } catch(e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners(); //loading has finished, rebuild again
    }
  }

  //app opens and get who logges in
  Future<bool> loadCurrentUser() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners(); //loading has started

    try {
      _user = await _authRepository.getCurrentUser();
      return _user != null;
    } catch(e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners(); //loading has finished, rebuild again
    }
  }
}