import 'package:flutter/foundation.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  String _name = '';
  String _email = '';


  final Map<String, String> _accounts = {};

  bool get isLoggedIn => _isLoggedIn;
  String get name => _name;
  String get email => _email;

  Future<void> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final e = email.trim().toLowerCase();
    _email = e;
    _name = _accounts[e] ?? e.split('@').first;
    _isLoggedIn = true;
    notifyListeners();
  }

  Future<void> register(String name, String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final e = email.trim().toLowerCase();
    _accounts[e] = name.trim();
    _email = e;
    _name = name.trim();
    _isLoggedIn = true;
    notifyListeners();
  }

  void logout() {
    _isLoggedIn = false;
    _name = '';
    _email = '';
    notifyListeners();
  }
}