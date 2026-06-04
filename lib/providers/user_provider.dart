import 'package:flutter/material.dart';
import 'package:stock_flutter/data/services/auth_service.dart';
import 'package:stock_flutter/domain/models/user.dart';

class UserProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  User? _user;
  String _message = '';
  bool _isLoading = false;

  User? get user => _user;
  String get message => _message;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;

  Future<void> login(String email, String password) async {
    _isLoading = true;
    _message = '';
    notifyListeners();

    _user = await _authService.login(email, password);

    if (_user != null) {
      _message = 'Authentifié avec succès';
    } else {
      _message = 'Email ou mot de passe incorrect';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    _message = '';
    notifyListeners();
  }
}
