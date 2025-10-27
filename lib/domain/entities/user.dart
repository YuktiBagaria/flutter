//lib/domain/entities/user.dart
import 'package:equatable/equatable.dart';

enum UserMode { pregnancy, postpartum }

/// Pure domain entity for User
/// This is independent of any data source or framework
class User extends Equatable {
  final String id;
  final String name;
  final String email;
  final UserMode mode;
  final DateTime? dueDate;
  final DateTime? babyDob;
  final String country;
  final List<String> emergencyContacts;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.mode,
    this.dueDate,
    this.babyDob,
    required this.country,
    this.emergencyContacts = const [],
  });

  // Business logic: Calculate current pregnancy week
  int? get currentWeek {
    if (mode == UserMode.pregnancy && dueDate != null) {
      final difference = dueDate!.difference(DateTime.now()).inDays;
      final weeks = 40 - (difference / 7).round();
      return weeks > 0 ? weeks : 1;
    }
    return null;
  }

  // Business logic: Calculate baby age
  int? get babyAgeInDays {
    if (mode == UserMode.postpartum && babyDob != null) {
      return DateTime.now().difference(babyDob!).inDays;
    }
    return null;
  }

  // Business logic: Get baby age in months
  int? get babyAgeInMonths {
    if (mode == UserMode.postpartum && babyDob != null) {
      return (babyAgeInDays! / 30).floor();
    }
    return null;
  }

  // Business logic: Check if in postpartum mode
  bool get isPostpartum => mode == UserMode.postpartum;

  // Business logic: Check if in pregnancy mode
  bool get isPregnancy => mode == UserMode.pregnancy;

  // Business logic: Check if emergency contacts are set
  bool get hasEmergencyContacts => emergencyContacts.isNotEmpty;

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        mode,
        dueDate,
        babyDob,
        country,
        emergencyContacts,
      ];
}