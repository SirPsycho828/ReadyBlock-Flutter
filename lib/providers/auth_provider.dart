import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/app_user.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  AppUser? _user;
  bool _loading = true;
  String? _error;
  StreamSubscription<User?>? _authSub;

  AppUser? get user => _user;
  bool get loading => _loading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  AuthProvider() {
    _init();
  }

  void _init() {
    _authSub = _authService.authStateChanges.listen(_onAuthStateChanged);
  }

  Future<void> _onAuthStateChanged(User? firebaseUser) async {
    if (firebaseUser != null) {
      _user = await _authService.fetchUserRole(firebaseUser.uid);
      _user ??= AppUser(
        uid: firebaseUser.uid,
        email: firebaseUser.email ?? '',
        role: 'unverified',
      );
    } else {
      _user = null;
    }
    _loading = false;
    notifyListeners();
  }

  Future<bool> signIn(String email, String password) async {
    _error = null;
    _loading = true;
    notifyListeners();

    final result = await _authService.signIn(email, password);
    if (!result.success) {
      _error = result.error;
      _loading = false;
      notifyListeners();
    }
    return result.success;
  }

  Future<bool> signUp(String email, String password) async {
    _error = null;
    _loading = true;
    notifyListeners();

    final result = await _authService.signUp(email, password);
    if (!result.success) {
      _error = result.error;
      _loading = false;
      notifyListeners();
    }
    return result.success;
  }

  Future<void> signOut() async {
    await _authService.signOut();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
