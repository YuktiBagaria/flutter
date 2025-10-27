//lib/data/repositories/user_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../datasources/remote/firebase_service.dart';
import '../../core/errors/exceptions.dart';
import '../../core/constants/app_constants.dart';

class UserRepository {
  final FirebaseService _firebaseService;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  UserRepository({FirebaseService? firebaseService})
      : _firebaseService = firebaseService ?? FirebaseService();

  /// Create a new user in Firestore
  Future<void> createUser(UserModel user) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.id)
          .set(user.toJson());
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw FirebaseException.permissionDenied();
      }
      throw FirebaseException(
        'Failed to create user: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw AppException('Failed to create user: ${e.toString()}');
    }
  }

  /// Get user by ID
  Future<UserModel?> getUser(String userId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .get();

      if (!doc.exists) {
        return null;
      }

      return UserModel.fromJson(doc.data()!);
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw FirebaseException.permissionDenied();
      }
      throw FirebaseException(
        'Failed to fetch user: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw AppException('Failed to fetch user: ${e.toString()}');
    }
  }

  /// Update user information
  Future<void> updateUser(UserModel user) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.id)
          .update(user.copyWith(updatedAt: DateTime.now()).toJson());
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw FirebaseException.permissionDenied();
      }
      throw FirebaseException(
        'Failed to update user: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw AppException('Failed to update user: ${e.toString()}');
    }
  }

  /// Update user's baby DOB
  Future<void> updateBabyDOB(String userId, DateTime babyDob) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update({
        'babyDob': babyDob.toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } on FirebaseException catch (e) {
      throw FirebaseException(
        'Failed to update baby DOB: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw AppException('Failed to update baby DOB: ${e.toString()}');
    }
  }

  /// Update user's country
  Future<void> updateCountry(String userId, String country) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update({
        'country': country,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } on FirebaseException catch (e) {
      throw FirebaseException(
        'Failed to update country: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw AppException('Failed to update country: ${e.toString()}');
    }
  }

  /// Update emergency contacts
  Future<void> updateEmergencyContacts(
    String userId,
    List<String> contacts,
  ) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update({
        'emergencyContacts': contacts,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } on FirebaseException catch (e) {
      throw FirebaseException(
        'Failed to update emergency contacts: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw AppException('Failed to update emergency contacts: ${e.toString()}');
    }
  }

  /// Update user mode (pregnancy/postpartum)
  Future<void> updateUserMode(String userId, UserMode mode) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update({
        'mode': mode.name,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } on FirebaseException catch (e) {
      throw FirebaseException(
        'Failed to update user mode: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw AppException('Failed to update user mode: ${e.toString()}');
    }
  }

  /// Delete user (soft delete - mark as inactive)
  Future<void> deleteUser(String userId) async {
    try {
      // Instead of actually deleting, you might want to mark as inactive
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .delete();
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw FirebaseException.permissionDenied();
      }
      throw FirebaseException(
        'Failed to delete user: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw AppException('Failed to delete user: ${e.toString()}');
    }
  }

  /// Stream user changes (real-time updates)
  Stream<UserModel?> getUserStream(String userId) {
    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists) return null;
      return UserModel.fromJson(snapshot.data()!);
    });
  }
}