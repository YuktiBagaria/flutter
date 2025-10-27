import 'package:firebase_auth/firebase_auth.dart';
import '../datasources/remote/firebase_service.dart';
import '../../core/errors/exceptions.dart';

class AuthRepository {
  final FirebaseService _firebaseService = FirebaseService();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  Future<User?> signUp(String email, String password) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user;
    } catch (e) {
      throw AuthException('Signup failed: ${e.toString()}');
    }
  }
  
  Future<User?> login(String email, String password) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user;
    } catch (e) {
      throw AuthException('Login failed: ${e.toString()}');
    }
  }
  
  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw AuthException('Logout failed: ${e.toString()}');
    }
  }
  
  User? getCurrentUser() {
    return _auth.currentUser;
  }
  
  Stream<User?> authStateChanges() {
    return _auth.authStateChanges();
  }
}