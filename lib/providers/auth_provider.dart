import 'package:flutter/foundation.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _errorMessage;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Initialize demo user for testing
  void initializeDemoUser() {
    _user = User(
      id: 'demo-user-1',
      name: 'User',
      email: 'user@ycore.com',
      company: 'YCore Technology',
      role: UserRole.user,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Simple demo login - accept any email/password
      _user = User(
        id: 'user-${DateTime.now().millisecondsSinceEpoch}',
        name: email.split('@').first,
        email: email,
        company: email.split('@').last.split('.')[0],
        role: UserRole.user,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Login failed. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String name, String email, String password, String company) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Simple demo registration
      _user = User(
        id: 'user-${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        email: email,
        company: company,
        role: UserRole.user,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Registration failed. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _user = null;
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}