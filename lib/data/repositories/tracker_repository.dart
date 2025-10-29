// lib/data/repositories/tracker_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart' as firestore;
import '../models/feeding_model.dart';
import '../models/sleep_model.dart';
import '../datasources/remote/firebase_service.dart';
import '../../core/errors/exceptions.dart';
import '../../core/constants/app_constants.dart';

class TrackerRepository {
  final FirebaseService _firebaseService;

  TrackerRepository({FirebaseService? firebaseService})
      : _firebaseService = firebaseService ?? FirebaseService();

  // Use the firestore instance from FirebaseService
  firestore.FirebaseFirestore get _db => _firebaseService.firestore;

  // Collection getters
  firestore.CollectionReference<Map<String, dynamic>> get _feedings =>
      _db.collection(AppConstants.feedingCollection);

  firestore.CollectionReference<Map<String, dynamic>> get _sleeps =>
      _db.collection(AppConstants.sleepCollection);

  // ==================== FEEDING TRACKER ====================

  Future<void> addFeeding(FeedingModel feeding) async {
    try {
      await _feedings.doc(feeding.id).set(feeding.toJson());
    } on firestore.FirebaseException catch (e) {
      throw firestore.FirebaseException(
        plugin: 'cloud_firestore',
        code: e.code,
        message: 'Failed to add feeding: ${e.message}',
      );
    } catch (e) {
      throw AppException('Failed to add feeding: ${e.toString()}');
    }
  }

  Future<List<FeedingModel>> getFeedings(String userId) async {
    try {
      final querySnapshot = await _feedings
          .where('userId', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => FeedingModel.fromJson(doc.data()))
          .toList();
    } on firestore.FirebaseException catch (e) {
      throw firestore.FirebaseException(
        plugin: 'cloud_firestore',
        code: e.code,
        message: 'Failed to fetch feedings: ${e.message}',
      );
    } catch (e) {
      throw AppException('Failed to fetch feedings: ${e.toString()}');
    }
  }

  Future<void> updateFeeding(FeedingModel feeding) async {
    try {
      await _feedings.doc(feeding.id).update(feeding.toJson());
    } on firestore.FirebaseException catch (e) {
      throw firestore.FirebaseException(
        plugin: 'cloud_firestore',
        code: e.code,
        message: 'Failed to update feeding: ${e.message}',
      );
    } catch (e) {
      throw AppException('Failed to update feeding: ${e.toString()}');
    }
  }

  Future<void> deleteFeeding(String feedingId) async {
    try {
      await _feedings.doc(feedingId).delete();
    } on firestore.FirebaseException catch (e) {
      throw firestore.FirebaseException(
        plugin: 'cloud_firestore',
        code: e.code,
        message: 'Failed to delete feeding: ${e.message}',
      );
    } catch (e) {
      throw AppException('Failed to delete feeding: ${e.toString()}');
    }
  }

  Stream<List<FeedingModel>> getFeedingsStream(String userId) {
    return _feedings
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => FeedingModel.fromJson(doc.data()))
            .toList())
        .handleError((error) {
      if (error is firestore.FirebaseException) {
        throw firestore.FirebaseException(
          plugin: 'cloud_firestore',
          code: error.code,
          message: 'Stream error: ${error.message}',
        );
      }
      throw AppException('Stream error: ${error.toString()}');
    });
  }

  // ==================== SLEEP TRACKER ====================

  Future<void> addSleep(SleepModel sleep) async {
    try {
      await _sleeps.doc(sleep.id).set(sleep.toJson());
    } on firestore.FirebaseException catch (e) {
      throw firestore.FirebaseException(
        plugin: 'cloud_firestore',
        code: e.code,
        message: 'Failed to add sleep: ${e.message}',
      );
    } catch (e) {
      throw AppException('Failed to add sleep: ${e.toString()}');
    }
  }

  Future<List<SleepModel>> getSleeps(String userId) async {
    try {
      final querySnapshot = await _sleeps
          .where('userId', isEqualTo: userId)
          .orderBy('startTime', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => SleepModel.fromJson(doc.data()))
          .toList();
    } on firestore.FirebaseException catch (e) {
      throw firestore.FirebaseException(
        plugin: 'cloud_firestore',
        code: e.code,
        message: 'Failed to fetch sleep entries: ${e.message}',
      );
    } catch (e) {
      throw AppException('Failed to fetch sleep entries: ${e.toString()}');
    }
  }

  Future<void> updateSleep(SleepModel sleep) async {
    try {
      await _sleeps.doc(sleep.id).update(sleep.toJson());
    } on firestore.FirebaseException catch (e) {
      throw firestore.FirebaseException(
        plugin: 'cloud_firestore',
        code: e.code,
        message: 'Failed to update sleep: ${e.message}',
      );
    } catch (e) {
      throw AppException('Failed to update sleep: ${e.toString()}');
    }
  }

  Future<void> deleteSleep(String sleepId) async {
    try {
      await _sleeps.doc(sleepId).delete();
    } on firestore.FirebaseException catch (e) {
      throw firestore.FirebaseException(
        plugin: 'cloud_firestore',
        code: e.code,
        message: 'Failed to delete sleep: ${e.message}',
      );
    } catch (e) {
      throw AppException('Failed to delete sleep: ${e.toString()}');
    }
  }

  // ==================== BATCH OPERATIONS ====================

  Future<Map<String, dynamic>> getAllTrackerData(String userId) async {
    try {
      final feedings = await getFeedings(userId);
      final sleeps = await getSleeps(userId);

      return {
        'feedings': feedings.map((f) => f.toJson()).toList(),
        'sleeps': sleeps.map((s) => s.toJson()).toList(),
      };
    } catch (e) {
      throw AppException('Failed to fetch all tracker data: ${e.toString()}');
    }
  }

  Future<void> deleteAllTrackerData(String userId) async {
    try {
      final feedingDocs = await _feedings.where('userId', isEqualTo: userId).get();
      for (var doc in feedingDocs.docs) {
        await doc.reference.delete();
      }

      final sleepDocs = await _sleeps.where('userId', isEqualTo: userId).get();
      for (var doc in sleepDocs.docs) {
        await doc.reference.delete();
      }
    } on firestore.FirebaseException catch (e) {
      throw firestore.FirebaseException(
        plugin: 'cloud_firestore',
        code: e.code,
        message: 'Failed to delete tracker data: ${e.message}',
      );
    } catch (e) {
      throw AppException('Failed to delete tracker data: ${e.toString()}');
    }
  }
}