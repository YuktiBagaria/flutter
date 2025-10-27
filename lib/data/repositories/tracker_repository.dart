//lib/data/repositories/tracker_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/feeding_model.dart';
import '../models/sleep_model.dart';
import '../models/medicine_model.dart';
import '../models/milestone_model.dart';
import '../datasources/remote/firebase_service.dart';
import '../../core/errors/exceptions.dart';
import '../../core/constants/app_constants.dart';

class TrackerRepository {
  final FirebaseService _firebaseService;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  TrackerRepository({FirebaseService? firebaseService})
      : _firebaseService = firebaseService ?? FirebaseService();

  // ==================== FEEDING TRACKER ====================

  /// Add a feeding entry
  Future<void> addFeeding(FeedingModel feeding) async {
    try {
      await _firestore
          .collection(AppConstants.feedingCollection)
          .doc(feeding.id)
          .set(feeding.toJson());
    } on FirebaseException catch (e) {
      throw FirebaseException(
        'Failed to add feeding: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw AppException('Failed to add feeding: ${e.toString()}');
    }
  }

  /// Get all feeding entries for a user
  Future<List<FeedingModel>> getFeedings(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection(AppConstants.feedingCollection)
          .where('userId', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => FeedingModel.fromJson(doc.data()))
          .toList();
    } on FirebaseException catch (e) {
      throw FirebaseException(
        'Failed to fetch feedings: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw AppException('Failed to fetch feedings: ${e.toString()}');
    }
  }

  /// Update a feeding entry
  Future<void> updateFeeding(FeedingModel feeding) async {
    try {
      await _firestore
          .collection(AppConstants.feedingCollection)
          .doc(feeding.id)
          .update(feeding.toJson());
    } on FirebaseException catch (e) {
      throw FirebaseException(
        'Failed to update feeding: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw AppException('Failed to update feeding: ${e.toString()}');
    }
  }

  /// Delete a feeding entry
  Future<void> deleteFeeding(String feedingId) async {
    try {
      await _firestore
          .collection(AppConstants.feedingCollection)
          .doc(feedingId)
          .delete();
    } on FirebaseException catch (e) {
      throw FirebaseException(
        'Failed to delete feeding: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw AppException('Failed to delete feeding: ${e.toString()}');
    }
  }

  /// Stream feeding entries (real-time)
  Stream<List<FeedingModel>> getFeedingsStream(String userId) {
    return _firestore
        .collection(AppConstants.feedingCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => FeedingModel.fromJson(doc.data()))
            .toList());
  }

  // ==================== SLEEP TRACKER ====================

  /// Add a sleep entry
  Future<void> addSleep(SleepModel sleep) async {
    try {
      await _firestore
          .collection(AppConstants.sleepCollection)
          .doc(sleep.id)
          .set(sleep.toJson());
    } on FirebaseException catch (e) {
      throw FirebaseException(
        'Failed to add sleep: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw AppException('Failed to add sleep: ${e.toString()}');
    }
  }

  /// Get all sleep entries for a user
  Future<List<SleepModel>> getSleeps(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection(AppConstants.sleepCollection)
          .where('userId', isEqualTo: userId)
          .orderBy('startTime', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => SleepModel.fromJson(doc.data()))
          .toList();
    } on FirebaseException catch (e) {
      throw FirebaseException(
        'Failed to fetch sleep entries: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw AppException('Failed to fetch sleep entries: ${e.toString()}');
    }
  }

  /// Update a sleep entry
  Future<void> updateSleep(SleepModel sleep) async {
    try {
      await _firestore
          .collection(AppConstants.sleepCollection)
          .doc(sleep.id)
          .update(sleep.toJson());
    } on FirebaseException catch (e) {
      throw FirebaseException(
        'Failed to update sleep: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw AppException('Failed to update sleep: ${e.toString()}');
    }
  }

  /// Delete a sleep entry
  Future<void> deleteSleep(String sleepId) async {
    try {
      await _firestore
          .collection(AppConstants.sleepCollection)
          .doc(sleepId)
          .delete();
    } on FirebaseException catch (e) {
      throw FirebaseException(
        'Failed to delete sleep: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw AppException('Failed to delete sleep: ${e.toString()}');
    }
  }

  // ==================== MEDICINE TRACKER ====================

  /// Add a medicine entry
  Future<void> addMedicine(MedicineModel medicine) async {
    try {
      await _firestore
          .collection(AppConstants.medicineCollection)
          .doc(medicine.id)
          .set(medicine.toJson());
    } on FirebaseException catch (e) {
      throw FirebaseException(
        'Failed to add medicine: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw AppException('Failed to add medicine: ${e.toString()}');
    }
  }

  /// Get all medicine entries for a user
  Future<List<MedicineModel>> getMedicines(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection(AppConstants.medicineCollection)
          .where('userId', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => MedicineModel.fromJson(doc.data()))
          .toList();
    } on FirebaseException catch (e) {
      throw FirebaseException(
        'Failed to fetch medicines: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw AppException('Failed to fetch medicines: ${e.toString()}');
    }
  }

  /// Update a medicine entry
  Future<void> updateMedicine(MedicineModel medicine) async {
    try {
      await _firestore
          .collection(AppConstants.medicineCollection)
          .doc(medicine.id)
          .update(medicine.toJson());
    } on FirebaseException catch (e) {
      throw FirebaseException(
        'Failed to update medicine: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw AppException('Failed to update medicine: ${e.toString()}');
    }
  }

  /// Delete a medicine entry
  Future<void> deleteMedicine(String medicineId) async {
    try {
      await _firestore
          .collection(AppConstants.medicineCollection)
          .doc(medicineId)
          .delete();
    } on FirebaseException catch (e) {
      throw FirebaseException(
        'Failed to delete medicine: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw AppException('Failed to delete medicine: ${e.toString()}');
    }
  }

  // ==================== MILESTONE TRACKER ====================

  /// Add a milestone entry
  Future<void> addMilestone(MilestoneModel milestone) async {
    try {
      await _firestore
          .collection(AppConstants.milestoneCollection)
          .doc(milestone.id)
          .set(milestone.toJson());
    } on FirebaseException catch (e) {
      throw FirebaseException(
        'Failed to add milestone: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw AppException('Failed to add milestone: ${e.toString()}');
    }
  }

  /// Get all milestone entries for a user
  Future<List<MilestoneModel>> getMilestones(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection(AppConstants.milestoneCollection)
          .where('userId', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => MilestoneModel.fromJson(doc.data()))
          .toList();
    } on FirebaseException catch (e) {
      throw FirebaseException(
        'Failed to fetch milestones: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw AppException('Failed to fetch milestones: ${e.toString()}');
    }
  }

  /// Update a milestone entry
  Future<void> updateMilestone(MilestoneModel milestone) async {
    try {
      await _firestore
          .collection(AppConstants.milestoneCollection)
          .doc(milestone.id)
          .update(milestone.toJson());
    } on FirebaseException catch (e) {
      throw FirebaseException(
        'Failed to update milestone: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw AppException('Failed to update milestone: ${e.toString()}');
    }
  }

  /// Delete a milestone entry
  Future<void> deleteMilestone(String milestoneId) async {
    try {
      await _firestore
          .collection(AppConstants.milestoneCollection)
          .doc(milestoneId)
          .delete();
    } on FirebaseException catch (e) {
      throw FirebaseException(
        'Failed to delete milestone: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw AppException('Failed to delete milestone: ${e.toString()}');
    }
  }

  // ==================== BATCH OPERATIONS ====================

  /// Get all tracker data for a user (for export functionality)
  Future<Map<String, dynamic>> getAllTrackerData(String userId) async {
    try {
      final feedings = await getFeedings(userId);
      final sleeps = await getSleeps(userId);
      final medicines = await getMedicines(userId);
      final milestones = await getMilestones(userId);

      return {
        'feedings': feedings.map((f) => f.toJson()).toList(),
        'sleeps': sleeps.map((s) => s.toJson()).toList(),
        'medicines': medicines.map((m) => m.toJson()).toList(),
        'milestones': milestones.map((m) => m.toJson()).toList(),
      };
    } catch (e) {
      throw AppException('Failed to fetch all tracker data: ${e.toString()}');
    }
  }

  /// Delete all tracker data for a user
  Future<void> deleteAllTrackerData(String userId) async {
    try {
      // Delete feedings
      final feedingDocs = await _firestore
          .collection(AppConstants.feedingCollection)
          .where('userId', isEqualTo: userId)
          .get();
      for (var doc in feedingDocs.docs) {
        await doc.reference.delete();
      }

      // Delete sleeps
      final sleepDocs = await _firestore
          .collection(AppConstants.sleepCollection)
          .where('userId', isEqualTo: userId)
          .get();
      for (var doc in sleepDocs.docs) {
        await doc.reference.delete();
      }

      // Delete medicines
      final medicineDocs = await _firestore
          .collection(AppConstants.medicineCollection)
          .where('userId', isEqualTo: userId)
          .get();
      for (var doc in medicineDocs.docs) {
        await doc.reference.delete();
      }

      // Delete milestones
      final milestoneDocs = await _firestore
          .collection(AppConstants.milestoneCollection)
          .where('userId', isEqualTo: userId)
          .get();
      for (var doc in milestoneDocs.docs) {
        await doc.reference.delete();
      }
    } on FirebaseException catch (e) {
      throw FirebaseException(
        'Failed to delete tracker data: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw AppException('Failed to delete tracker data: ${e.toString()}');
    }
  }
}