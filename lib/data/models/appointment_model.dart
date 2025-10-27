// lib/data/models/appointment_model.dart
import 'package:equatable/equatable.dart';

enum AppointmentType {
  prenatal,
  postpartum,
  pediatric,
  vaccination,
  ultrasound,
  other,
}

enum AppointmentStatus {
  upcoming,
  completed,
  cancelled,
  rescheduled,
}

class AppointmentModel extends Equatable {
  final String id;
  final String userId;
  final String title;
  final AppointmentType type;
  final DateTime dateTime;
  final String location;
  final String? doctorName;
  final String? notes;
  final AppointmentStatus status;
  final String? reminderTime; // e.g., "1 day before", "2 hours before"
  final DateTime createdAt;
  final DateTime updatedAt;

  const AppointmentModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.type,
    required this.dateTime,
    required this.location,
    this.doctorName,
    this.notes,
    this.status = AppointmentStatus.upcoming,
    this.reminderTime,
    required this.createdAt,
    required this.updatedAt,
  });

  // Check if appointment is today
  bool get isToday {
    final now = DateTime.now();
    return dateTime.year == now.year &&
        dateTime.month == now.month &&
        dateTime.day == now.day;
  }

  // Check if appointment is upcoming (in future)
  bool get isUpcoming {
    return dateTime.isAfter(DateTime.now()) && 
           status == AppointmentStatus.upcoming;
  }

  // Check if appointment is overdue (past and not completed)
  bool get isOverdue {
    return dateTime.isBefore(DateTime.now()) && 
           status == AppointmentStatus.upcoming;
  }

  // Get days until appointment
  int get daysUntil {
    return dateTime.difference(DateTime.now()).inDays;
  }

  // Get hours until appointment
  int get hoursUntil {
    return dateTime.difference(DateTime.now()).inHours;
  }

  // Get formatted type string
  String get typeString {
    switch (type) {
      case AppointmentType.prenatal:
        return 'Prenatal Checkup';
      case AppointmentType.postpartum:
        return 'Postpartum Checkup';
      case AppointmentType.pediatric:
        return 'Pediatric Visit';
      case AppointmentType.vaccination:
        return 'Vaccination';
      case AppointmentType.ultrasound:
        return 'Ultrasound';
      case AppointmentType.other:
        return 'Appointment';
    }
  }

  AppointmentModel copyWith({
    String? id,
    String? userId,
    String? title,
    AppointmentType? type,
    DateTime? dateTime,
    String? location,
    String? doctorName,
    String? notes,
    AppointmentStatus? status,
    String? reminderTime,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AppointmentModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      type: type ?? this.type,
      dateTime: dateTime ?? this.dateTime,
      location: location ?? this.location,
      doctorName: doctorName ?? this.doctorName,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      reminderTime: reminderTime ?? this.reminderTime,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'type': type.name,
      'dateTime': dateTime.toIso8601String(),
      'location': location,
      'doctorName': doctorName,
      'notes': notes,
      'status': status.name,
      'reminderTime': reminderTime,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    return AppointmentModel(
      id: json['id'],
      userId: json['userId'],
      title: json['title'],
      type: AppointmentType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => AppointmentType.other,
      ),
      dateTime: DateTime.parse(json['dateTime']),
      location: json['location'],
      doctorName: json['doctorName'],
      notes: json['notes'],
      status: AppointmentStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => AppointmentStatus.upcoming,
      ),
      reminderTime: json['reminderTime'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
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
        reminderTime,
        createdAt,
        updatedAt,
      ];
}