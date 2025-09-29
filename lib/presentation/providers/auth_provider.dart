import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/datasources/remote/firebase_service.dart';
import '../../data/models/user_model.dart';

enum AuthState { authenticated, unauthenticated, loading }

class AuthProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  
  AuthState _authState = AuthState.unauthenticated;
  User? _firebaseUser;
  UserModel? _userModel;
  String? _errorMessage;

  AuthState get authState => _authState;
  User? get firebaseUser => _firebaseUser;
  UserModel? get userModel => _userModel;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _authState == AuthState.authenticated;

  AuthProvider() {
    _init();
  }

  void _init() {
    _firebaseService.authStateChanges.listen((User? user) {
      if (user != null) {
        _firebaseUser = user;
        _loadUserModel();
      } else {
        _firebaseUser = null;
        _userModel = null;
        _authState = AuthState.unauthenticated;
        notifyListeners();
      }
    });
  }

  Future<void> _loadUserModel() async {
    if (_firebaseUser != null) {
      try {
        _userModel = await _firebaseService.getUser(_firebaseUser!.uid);
        _authState = AuthState.authenticated;
      } catch (e) {
        print('Error loading user model: $e');
        _authState = AuthState.unauthenticated;
        _errorMessage = e.toString();
      }
      notifyListeners();
    }
  }

  Future<bool> signIn(String email, String password) async {
    try {
      _authState = AuthState.loading;
      _errorMessage = null;
      notifyListeners();

      await _firebaseService.signInWithEmailAndPassword(email, password);
      return true;
    } catch (e) {
      _authState = AuthState.unauthenticated;
      _errorMessage = _getErrorMessage(e.toString());
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUp({
    required String email, 
    required String password,
    required String name,
    required UserMode mode,
    DateTime? dueDate,
    DateTime? babyDob,
    required String country,
  }) async {
    try {
      _authState = AuthState.loading;
      _errorMessage = null;
      notifyListeners();

      final credential = await _firebaseService.createUserWithEmailAndPassword(email, password);
      
      if (credential.user != null) {
        final user = UserModel(
          id: credential.user!.uid,
          name: name,
          email: email,
          mode: mode,
          dueDate: dueDate,
          babyDob: babyDob,
          country: country,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        await _firebaseService.createUser(user);
        return true;
      }
      return false;
    } catch (e) {
      _authState = AuthState.unauthenticated;
      _errorMessage = _getErrorMessage(e.toString());
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    await _firebaseService.signOut();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  String _getErrorMessage(String error) {
    if (error.contains('user-not-found')) {
      return 'No user found with this email address.';
    } else if (error.contains('wrong-password')) {
      return 'Incorrect password.';
    } else if (error.contains('email-already-in-use')) {
      return 'An account already exists with this email.';
    } else if (error.contains('weak-password')) {
      return 'Password is too weak.';
    } else if (error.contains('invalid-email')) {
      return 'Invalid email address.';
    }
    return 'An error occurred. Please try again.';
  }
}