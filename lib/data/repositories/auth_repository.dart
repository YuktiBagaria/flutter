//lib/data/repositories/auth_repository.dart
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/errors/exceptions.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  Future<User?> signUp(String email, String password) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          throw AuthException.emailAlreadyInUse();
        case 'weak-password':
          throw AuthException.weakPassword();
        case 'invalid-email':
          throw AuthException('Invalid email format', code: 'invalid-email');
        default:
          throw AuthException('Signup failed: ${e.message}', code: e.code);
      }
    } catch (e) {
      throw AuthException('Signup failed');
    }
  }
  
  Future<User?> login(String email, String password) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          throw AuthException.userNotFound();
        case 'wrong-password':
          throw AuthException.invalidCredentials();
        case 'invalid-email':
          throw AuthException('Invalid email format', code: 'invalid-email');
        default:
          throw AuthException('Login failed: ${e.message}', code: e.code);
      }
    } catch (e) {
      throw AuthException('Login failed');
    }
  }
  
  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw AuthException('Logout failed');
    }
  }
  
  User? getCurrentUser() {
    return _auth.currentUser;
  }
  
  Stream<User?> authStateChanges() {
    return _auth.authStateChanges();
  }

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          throw AuthException.userNotFound();
        default:
          throw AuthException('Password reset failed', code: e.code);
      }
    }
  }
}
