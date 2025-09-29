// lib/data/models/medicine_model.dart
import 'package:equatable/equatable.dart';

enum MedicineCategory { prenatalVitamin, vitamin, supplement, prescribed, other }

enum MedicineFrequency {
  onceDaily,
  twiceDaily,
  threeTimes,
  fourTimes,
  everyOtherDay,
  weekly,
  asNeeded
}

class MedicineModel extends Equatable {
  final String id;
  final String name;
  final String dosage;
  final MedicineCategory category;
  final MedicineFrequency frequency;
  final List<String> scheduledTimes; // stored as "HH:mm" format
  final DateTime startDate;
  final DateTime? endDate;
  final String? notes;
  final String userId;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MedicineModel({
    required this.id,
    required this.name,
    required this.dosage,
    required this.category,
    required this.frequency,
    required this.scheduledTimes,
    required this.startDate,
    this.endDate,
    this.notes,
    required this.userId,
    required this.createdAt,
    required this.updatedAt,
  });

  // Helper getter for frequency text
  String get frequencyText {
    switch (frequency) {
      case MedicineFrequency.onceDaily:
        return 'Once daily';
      case MedicineFrequency.twiceDaily:
        return 'Twice daily';
      case MedicineFrequency.threeTimes:
        return 'Three times daily';
      case MedicineFrequency.fourTimes:
        return 'Four times daily';
      case MedicineFrequency.everyOtherDay:
        return 'Every other day';
      case MedicineFrequency.weekly:
        return 'Weekly';
      case MedicineFrequency.asNeeded:
        return 'As needed';
    }
  }

  // Helper getter for category text
  String get categoryText {
    switch (category) {
      case MedicineCategory.prenatalVitamin:
        return 'Prenatal Vitamin';
      case MedicineCategory.vitamin:
        return 'Vitamin';
      case MedicineCategory.supplement:
        return 'Supplement';
      case MedicineCategory.prescribed:
        return 'Prescribed';
      case MedicineCategory.other:
        return 'Other';
    }
  }

  // Check if medicine is active (not ended)
  bool get isActive {
    if (endDate == null) return true;
    return DateTime.now().isBefore(endDate!);
  }

  MedicineModel copyWith({
    String? id,
    String? name,
    String? dosage,
    MedicineCategory? category,
    MedicineFrequency? frequency,
    List<String>? scheduledTimes,
    DateTime? startDate,
    DateTime? endDate,
    String? notes,
    String? userId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MedicineModel(
      id: id ?? this.id,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      category: category ?? this.category,
      frequency: frequency ?? this.frequency,
      scheduledTimes: scheduledTimes ?? this.scheduledTimes,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      notes: notes ?? this.notes,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'dosage': dosage,
      'category': category.name,
      'frequency': frequency.name,
      'scheduledTimes': scheduledTimes,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'notes': notes,
      'userId': userId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory MedicineModel.fromJson(Map<String, dynamic> json) {
    return MedicineModel(
      id: json['id'],
      name: json['name'],
      dosage: json['dosage'],
      category: MedicineCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => MedicineCategory.other,
      ),
      frequency: MedicineFrequency.values.firstWhere(
        (e) => e.name == json['frequency'],
        orElse: () => MedicineFrequency.onceDaily,
      ),
      scheduledTimes: List<String>.from(json['scheduledTimes'] ?? []),
      startDate: DateTime.parse(json['startDate']),
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : null,
      notes: json['notes'],
      userId: json['userId'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        dosage,
        category,
        frequency,
        scheduledTimes,
        startDate,
        endDate,
        notes,
        userId,
        createdAt,
        updatedAt,
      ];
}

// Medicine Dose tracking model
class MedicineDoseModel extends Equatable {
  final String id;
  final String medicineId;
  final DateTime scheduledTime;
  final DateTime? takenTime;
  final bool isTaken;
  final bool isSkipped;
  final String? notes;
  final String userId;

  const MedicineDoseModel({
    required this.id,
    required this.medicineId,
    required this.scheduledTime,
    this.takenTime,
    this.isTaken = false,
    this.isSkipped = false,
    this.notes,
    required this.userId,
  });

  // Check if dose is overdue
  bool get isOverdue {
    if (isTaken || isSkipped) return false;
    return DateTime.now().isAfter(scheduledTime);
  }

  // Check if dose is due soon (within 15 minutes)
  bool get isDueSoon {
    if (isTaken || isSkipped) return false;
    final now = DateTime.now();
    final timeDiff = scheduledTime.difference(now).inMinutes;
    return timeDiff >= 0 && timeDiff <= 15;
  }

  MedicineDoseModel copyWith({
    String? id,
    String? medicineId,
    DateTime? scheduledTime,
    DateTime? takenTime,
    bool? isTaken,
    bool? isSkipped,
    String? notes,
    String? userId,
  }) {
    return MedicineDoseModel(
      id: id ?? this.id,
      medicineId: medicineId ?? this.medicineId,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      takenTime: takenTime ?? this.takenTime,
      isTaken: isTaken ?? this.isTaken,
      isSkipped: isSkipped ?? this.isSkipped,
      notes: notes ?? this.notes,
      userId: userId ?? this.userId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'medicineId': medicineId,
      'scheduledTime': scheduledTime.toIso8601String(),
      'takenTime': takenTime?.toIso8601String(),
      'isTaken': isTaken,
      'isSkipped': isSkipped,
      'notes': notes,
      'userId': userId,
    };
  }

  factory MedicineDoseModel.fromJson(Map<String, dynamic> json) {
    return MedicineDoseModel(
      id: json['id'],
      medicineId: json['medicineId'],
      scheduledTime: DateTime.parse(json['scheduledTime']),
      takenTime: json['takenTime'] != null 
          ? DateTime.parse(json['takenTime']) 
          : null,
      isTaken: json['isTaken'] ?? false,
      isSkipped: json['isSkipped'] ?? false,
      notes: json['notes'],
      userId: json['userId'],
    );
  }

  @override
  List<Object?> get props => [
        id,
        medicineId,
        scheduledTime,
        takenTime,
        isTaken,
        isSkipped,
        notes,
        userId,
      ];
}