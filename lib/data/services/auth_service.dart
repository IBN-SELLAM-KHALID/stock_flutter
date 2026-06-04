import 'package:stock_flutter/domain/models/user.dart';

class AuthService {
  User? _currentUser;

  User? get currentUser => _currentUser;

  Future<User?> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 400));

    // Simulate authentication - replace with Firebase Auth in production
    if (email.isNotEmpty && password.length >= 6) {
      _currentUser = User(
        id: 'user_${email.hashCode}',
        email: email,
        firstName: email.split('@')[0],
        lastName: '',
      );
      return _currentUser;
    }
    return null;
  }

  Future<void> logout() async {
    _currentUser = null;
  }
}
