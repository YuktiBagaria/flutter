import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/usecases/auth_usecases.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../core/errors/exceptions.dart';

enum AuthState {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}

class AuthProvider extends ChangeNotifier {
  final AuthUsecases _authUsecases = AuthUsecases(
    authRepository: AuthRepository(),
    userRepository: UserRepository(),
  );

  AuthState _state = AuthState.initial;
  String? _errorMessage;
  User? _currentUser;

  AuthState get state => _state;
  String? get errorMessage => _errorMessage;
  User? get currentUser => _currentUser;
  bool get isAuthenticated => _state == AuthState.authenticated;

  AuthProvider() {
    _init();
  }

  void _init() {
    _authUsecases.authStateChanges.listen((user) {
      if (user != null) {
        _currentUser = user;
        _state = AuthState.authenticated;
      } else {
        _currentUser = null;
        _state = AuthState.unauthenticated;
      }
      notifyListeners();
    });
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String name,
    required String country,
    required DateTime babyDob,
  }) async {
    try {
      _state = AuthState.loading;
      _errorMessage = null;
      notifyListeners();

      final user = await _authUsecases.signUp(
        email: email,
        password: password,
        name: name,
        country: country,
        babyDob: babyDob,
      );

      if (user != null) {
        _currentUser = user;
        _state = AuthState.authenticated;
        notifyListeners();
        return true;
      }

      _state = AuthState.error;
      _errorMessage = 'Signup failed';
      notifyListeners();
      return false;
    } on AuthException catch (e) {
      _state = AuthState.error;
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      _state = AuthState.error;
      _errorMessage = 'An unexpected error occurred';
      notifyListeners();
      return false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      _state = AuthState.loading;
      _errorMessage = null;
      notifyListeners();

      final user = await _authUsecases.login(
        email: email,
        password: password,
      );

      if (user != null) {
        _currentUser = user;
        _state = AuthState.authenticated;
        notifyListeners();
        return true;
      }

      _state = AuthState.error;
      _errorMessage = 'Login failed';
      notifyListeners();
      return false;
    } on AuthException catch (e) {
      _state = AuthState.error;
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      _state = AuthState.error;
      _errorMessage = 'An unexpected error occurred';
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _authUsecases.logout();
      _currentUser = null;
      _state = AuthState.unauthenticated;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Logout failed';
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> signUpWithDetails({
    required String email,
    required String password,
    required DateTime babyDOB,
    required String country,
  }) async {
    try {
      _state = AuthState.loading;
      _errorMessage = null;
      notifyListeners();

      // 1. Create Firebase Auth user
      final credential = await _authUsecases.signUp(
        email: email,
        password: password,
      );

      if (credential == null || credential.user == null) {
        throw AppException('Failed to create account');
      }

      // 2. Save additional user data
      await _authUsecases.saveUserData(
        uid: credential.user!.uid,
        data: {
          'babyDob': babyDOB.toIso8601String(),
          'country': country,
          'createdAt': DateTime.now().toIso8601String(),
        },
      );

      _currentUser = credential.user;
      _state = AuthState.authenticated;
      notifyListeners();
      
      return true;
    } catch (e) {
      _state = AuthState.error;
      _errorMessage = _getReadableError(e);
      notifyListeners();
      return false;
    }
  }

  String _getReadableError(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
          return 'This email is already registered';
        case 'weak-password':
          return 'Password is too weak';
        default:
          return error.message ?? 'Authentication failed';
      }
    }
    return error.toString();
  }
}
