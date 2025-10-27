//lib/data/repositories/auth_repository.dart
import 'package:firebase_auth/firebase_auth.dart';
import '../datasources/remote/firebase_service.dart';
import '../../core/errors/exceptions.dart';

class AuthRepository {
  // Remove the unused _firebaseService if you're not using it
  // Or keep it if you plan to use it for other Firebase operations
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  Future<User?> signUp(String email, String password) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      // Handle specific Firebase Auth errors
      switch (e.code) {
        case 'email-already-in-use':
          throw AuthException.emailAlreadyInUse();
        case 'weak-password':
          throw AuthException.weakPassword();
        case 'invalid-email':
          throw AuthException('Invalid email format', code: 'invalid-email');
        case 'operation-not-allowed':
          throw AuthException.operationNotAllowed();
        default:
          throw AuthException('Signup failed: ${e.message}', code: e.code);
      }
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
    } on FirebaseAuthException catch (e) {
      // Handle specific Firebase Auth errors
      switch (e.code) {
        case 'user-not-found':
          throw AuthException.userNotFound();
        case 'wrong-password':
          throw AuthException.invalidCredentials();
        case 'invalid-email':
          throw AuthException('Invalid email format', code: 'invalid-email');
        case 'user-disabled':
          throw AuthException.userDisabled();
        case 'too-many-requests':
          throw AuthException.tooManyRequests();
        default:
          throw AuthException('Login failed: ${e.message}', code: e.code);
      }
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

  /// Send password reset email
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          throw AuthException.userNotFound();
        case 'invalid-email':
          throw AuthException('Invalid email format', code: 'invalid-email');
        default:
          throw AuthException('Password reset failed: ${e.message}', code: e.code);
      }
    } catch (e) {
      throw AuthException('Password reset failed: ${e.toString()}');
    }
  }

  /// Update user email
  Future<void> updateEmail(String newEmail) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw AuthException('No user logged in', code: 'no-user');
      }
      await user.updateEmail(newEmail);
    } on FirebaseAuthException catch (e) {
      throw AuthException('Email update failed: ${e.message}', code: e.code);
    } catch (e) {
      throw AuthException('Email update failed: ${e.toString()}');
    }
  }

  /// Update user password
  Future<void> updatePassword(String newPassword) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw AuthException('No user logged in', code: 'no-user');
      }
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw AuthException('Password update failed: ${e.message}', code: e.code);
    } catch (e) {
      throw AuthException('Password update failed: ${e.toString()}');
    }
  }

  /// Delete user account
  Future<void> deleteAccount() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw AuthException('No user logged in', code: 'no-user');
      }
      await user.delete();
    } on FirebaseAuthException catch (e) {
      throw AuthException('Account deletion failed: ${e.message}', code: e.code);
    } catch (e) {
      throw AuthException('Account deletion failed: ${e.toString()}');
    }
  }
}