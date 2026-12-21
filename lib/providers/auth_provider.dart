import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  late final StreamSubscription<AuthState> _sub;

  User? _user;

  AuthProvider() {
    _user = _supabase.auth.currentUser;
    _sub = _supabase.auth.onAuthStateChange.listen((data) {
      _user = data.session?.user;
      notifyListeners();
    });
  }

  bool get isLoggedIn => _user != null;
  String? get userId => _user?.id;
  String get email => _user?.email ?? '';
  String get name =>
      (_user?.userMetadata?['full_name'] as String?) ??
      (email.isNotEmpty ? email.split('@').first : '');

  Future<void> login(String email, String password) async {
    await _supabase.auth.signInWithPassword(
      email: email.trim().toLowerCase(),
      password: password,
    );
  }

  Future<void> register(String name, String email, String password) async {
    await _supabase.auth.signUp(
      email: email.trim().toLowerCase(),
      password: password,
      data: {'full_name': name.trim()},
    );
  }

  Future<void> logout() async {
    await _supabase.auth.signOut();
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}