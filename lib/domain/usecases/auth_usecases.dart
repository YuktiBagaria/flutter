import 'package:firebase_auth/firebase_auth.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/models/user_model.dart';
import '../../core/errors/exceptions.dart';

class AuthUsecases {
  final AuthRepository _authRepository;
  final UserRepository _userRepository;

  AuthUsecases({
    required AuthRepository authRepository,
    required UserRepository userRepository,
  })  : _authRepository = authRepository,
        _userRepository = userRepository;

  /// Sign up with baby info (all in one step)
  Future<User?> signUp({
    required String email,
    required String password,
    required String name,
    required String country,
    required DateTime babyDob,
  }) async {
    try {
      // Step 1: Create Firebase Auth account
      final user = await _authRepository.signUp(email, password);
      
      if (user == null) {
        throw AuthException('Failed to create account');
      }

      // Step 2: Create user profile in Firestore
      final userModel = UserModel(
        id: user.uid,
        name: name,
        email: email,
        mode: UserMode.postpartum, // Always postpartum in light version
        babyDob: babyDob,
        country: country,
        emergencyContacts: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _userRepository.createUser(userModel);

      return user;
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Signup failed');
    }
  }

  /// Login
  Future<User?> login({
    required String email,
    required String password,
  }) async {
    try {
      final user = await _authRepository.login(email, password);
      
      if (user == null) {
        throw AuthException('Login failed');
      }

      // Validate user profile exists
      final userProfile = await _userRepository.getUser(user.uid);
      if (userProfile == null) {
        throw AuthException('User profile not found');
      }

      return user;
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Login failed');
    }
  }

  /// Logout
  Future<void> logout() async {
    await _authRepository.logout();
  }

  /// Get current user
  User? getCurrentUser() {
    return _authRepository.getCurrentUser();
  }

  /// Auth state stream
  Stream<User?> get authStateChanges {
    return _authRepository.authStateChanges();
  }

  /// Check if authenticated
  bool isAuthenticated() {
    return _authRepository.getCurrentUser() != null;
  }
}

