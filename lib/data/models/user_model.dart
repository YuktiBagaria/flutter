import 'package:equatable/equatable.dart';

enum UserMode { pregnancy, postpartum }

class UserModel extends Equatable {
  final String id;
  final String name;
  final String email;
  final UserMode mode;
  final DateTime? dueDate;
  final DateTime? babyDob;
  final String country;
  final List<String> emergencyContacts;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.mode,
    this.dueDate,
    this.babyDob,
    required this.country,
    this.emergencyContacts = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  // Calculate current pregnancy week
  int? get currentWeek {
    if (mode == UserMode.pregnancy && dueDate != null) {
      final difference = dueDate!.difference(DateTime.now()).inDays;
      final weeks = 40 - (difference / 7).round();
      return weeks > 0 ? weeks : 1;
    }
    return null;
  }

  // Calculate baby age in days
  int? get babyAgeInDays {
    if (mode == UserMode.postpartum && babyDob != null) {
      return DateTime.now().difference(babyDob!).inDays;
    }
    return null;
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    UserMode? mode,
    DateTime? dueDate,
    DateTime? babyDob,
    String? country,
    List<String>? emergencyContacts,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      mode: mode ?? this.mode,
      dueDate: dueDate ?? this.dueDate,
      babyDob: babyDob ?? this.babyDob,
      country: country ?? this.country,
      emergencyContacts: emergencyContacts ?? this.emergencyContacts,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'mode': mode.name,
      'dueDate': dueDate?.toIso8601String(),
      'babyDob': babyDob?.toIso8601String(),
      'country': country,
      'emergencyContacts': emergencyContacts,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      mode: UserMode.values.firstWhere((e) => e.name == json['mode']),
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
      babyDob: json['babyDob'] != null ? DateTime.parse(json['babyDob']) : null,
      country: json['country'] ?? 'US',
      emergencyContacts: List<String>.from(json['emergencyContacts'] ?? []),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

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
        createdAt,
        updatedAt,
      ];
}