//lib/domain/entities/tracker_entry.dart
import 'package:equatable/equatable.dart';

/// Abstract base class for all tracker entries
/// This defines the common interface for feeding, sleep, medicine, and milestone trackers
abstract class TrackerEntry extends Equatable {
  final String id;
  final String userId;
  final DateTime timestamp;
  final String? notes;

  const TrackerEntry({
    required this.id,
    required this.userId,
    required this.timestamp,
    this.notes,
  });

  // Business logic: Check if entry is from today
  bool get isToday {
    final now = DateTime.now();
    return timestamp.year == now.year &&
        timestamp.month == now.month &&
        timestamp.day == now.day;
  }

  // Business logic: Get time ago string
  String get timeAgo {
    final difference = DateTime.now().difference(timestamp);
    
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  // Business logic: Get hours since entry
  int get hoursSince => DateTime.now().difference(timestamp).inHours;

  // Business logic: Get minutes since entry
  int get minutesSince => DateTime.now().difference(timestamp).inMinutes;

  @override
  List<Object?> get props => [id, userId, timestamp, notes];
}

/// Feeding tracker entry entity
class FeedingEntry extends TrackerEntry {
  final String feedingType; // 'Breastfeeding', 'Bottle', 'Solid Food'
  final int durationMinutes;
  final String? side; // 'Left', 'Right', 'Both' (for breastfeeding)
  final double? amount; // Amount in ml (for bottle)

  const FeedingEntry({
    required super.id,
    required super.userId,
    required super.timestamp,
    super.notes,
    required this.feedingType,
    required this.durationMinutes,
    this.side,
    this.amount,
  });

  // Business logic: Check if it's breastfeeding
  bool get isBreastfeeding => feedingType == 'Breastfeeding';

  // Business logic: Check if it's bottle feeding
  bool get isBottleFeeding => feedingType == 'Bottle';

  // Business logic: Check if it's solid food
  bool get isSolidFood => feedingType == 'Solid Food';

  // Business logic: Get duration in hours and minutes
  String get durationString {
    final hours = durationMinutes ~/ 60;
    final minutes = durationMinutes % 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }

  @override
  List<Object?> get props => [
        ...super.props,
        feedingType,
        durationMinutes,
        side,
        amount,
      ];
}

/// Sleep tracker entry entity
class SleepEntry extends TrackerEntry {
  final DateTime startTime;
  final DateTime endTime;
  final String quality; // 'Good', 'Fair', 'Poor'

  const SleepEntry({
    required super.id,
    required super.userId,
    required super.timestamp,
    super.notes,
    required this.startTime,
    required this.endTime,
    required this.quality,
  });

  // Business logic: Calculate duration in minutes
  int get durationMinutes => endTime.difference(startTime).inMinutes;

  // Business logic: Calculate duration in hours
  double get durationHours => durationMinutes / 60;

  // Business logic: Get formatted duration string
  String get durationString {
    final hours = durationMinutes ~/ 60;
    final minutes = durationMinutes % 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }

  // Business logic: Check if it's a good quality sleep
  bool get isGoodQuality => quality == 'Good';

  // Business logic: Check if sleep is long enough (>2 hours is considered good for babies)
  bool get isAdequateDuration => durationHours >= 2;

  @override
  List<Object?> get props => [
        ...super.props,
        startTime,
        endTime,
        quality,
      ];
}

/// Medicine tracker entry entity
class MedicineEntry extends TrackerEntry {
  final String medicineName;
  final String dosage;
  final String frequency; // 'Once Daily', 'Twice Daily', etc.
  final DateTime? nextDoseTime;

  const MedicineEntry({
    required super.id,
    required super.userId,
    required super.timestamp,
    super.notes,
    required this.medicineName,
    required this.dosage,
    required this.frequency,
    this.nextDoseTime,
  });

  // Business logic: Check if next dose is overdue
  bool get isNextDoseOverdue {
    if (nextDoseTime == null) return false;
    return DateTime.now().isAfter(nextDoseTime!);
  }

  // Business logic: Get hours until next dose
  int? get hoursUntilNextDose {
    if (nextDoseTime == null) return null;
    return nextDoseTime!.difference(DateTime.now()).inHours;
  }

  // Business logic: Check if dose is due soon (within 1 hour)
  bool get isDueSoon {
    if (nextDoseTime == null) return false;
    final hoursUntil = hoursUntilNextDose ?? 0;
    return hoursUntil > 0 && hoursUntil <= 1;
  }

  @override
  List<Object?> get props => [
        ...super.props,
        medicineName,
        dosage,
        frequency,
        nextDoseTime,
      ];
}

/// Milestone tracker entry entity
class MilestoneEntry extends TrackerEntry {
  final String milestoneName;
  final String category; // 'Physical', 'Cognitive', 'Social', 'Language'
  final int babyAgeInMonths;
  final bool isAchieved;

  const MilestoneEntry({
    required super.id,
    required super.userId,
    required super.timestamp,
    super.notes,
    required this.milestoneName,
    required this.category,
    required this.babyAgeInMonths,
    this.isAchieved = true,
  });

  // Business logic: Check if milestone is early
  bool isEarlyForAge(int expectedMonths) {
    return babyAgeInMonths < expectedMonths;
  }

  // Business logic: Check if milestone is on time
  bool isOnTimeForAge(int expectedMonths, {int toleranceMonths = 1}) {
    return (babyAgeInMonths - expectedMonths).abs() <= toleranceMonths;
  }

  // Business logic: Check if milestone is delayed
  bool isDelayedForAge(int expectedMonths, {int toleranceMonths = 2}) {
    return babyAgeInMonths > (expectedMonths + toleranceMonths);
  }

  @override
  List<Object?> get props => [
        ...super.props,
        milestoneName,
        category,
        babyAgeInMonths,
        isAchieved,
      ];
}

/// Appointment entity
class Appointment extends Equatable {
  final String id;
  final String userId;
  final String title;
  final String type; // 'Prenatal', 'Postpartum', 'Pediatric', 'Vaccination'
  final DateTime dateTime;
  final String location;
  final String? doctorName;
  final String? notes;
  final String status; // 'Upcoming', 'Completed', 'Cancelled'

  const Appointment({
    required this.id,
    required this.userId,
    required this.title,
    required this.type,
    required this.dateTime,
    required this.location,
    this.doctorName,
    this.notes,
    required this.status,
  });

  // Business logic: Check if appointment is today
  bool get isToday {
    final now = DateTime.now();
    return dateTime.year == now.year &&
        dateTime.month == now.month &&
        dateTime.day == now.day;
  }

  // Business logic: Check if appointment is upcoming
  bool get isUpcoming {
    return dateTime.isAfter(DateTime.now()) && status == 'Upcoming';
  }

  // Business logic: Check if appointment is overdue
  bool get isOverdue {
    return dateTime.isBefore(DateTime.now()) && status == 'Upcoming';
  }

  // Business logic: Get days until appointment
  int get daysUntil {
    return dateTime.difference(DateTime.now()).inDays;
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        title,
        type,
        dateTime,
        location,
        doctorName,
        notes,
        status,
      ];
}