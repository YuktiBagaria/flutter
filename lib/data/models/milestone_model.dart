// lib/data/models/milestone_model.dart
import 'package:equatable/equatable.dart';

enum MilestoneCategory {
  physical,
  cognitive,
  social,
  communication,
  other
}

class MilestoneModel extends Equatable {
  final String id;
  final String title;
  final String description;
  final DateTime achievedDate;
  final MilestoneCategory category;
  final String? notes;
  final List<String> photos; // photo file paths
  final String userId;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MilestoneModel({
    required this.id,
    required this.title,
    required this.description,
    required this.achievedDate,
    required this.category,
    this.notes,
    this.photos = const [],
    required this.userId,
    required this.createdAt,
    required this.updatedAt,
  });

  // Helper getter for category text
  String get categoryText {
    switch (category) {
      case MilestoneCategory.physical:
        return 'Physical';
      case MilestoneCategory.cognitive:
        return 'Cognitive';
      case MilestoneCategory.social:
        return 'Social';
      case MilestoneCategory.communication:
        return 'Communication';
      case MilestoneCategory.other:
        return 'Other';
    }
  }

  // Calculate baby's age when milestone was achieved
  String getAgeAtMilestone(DateTime babyBirthDate) {
    final ageInDays = achievedDate.difference(babyBirthDate).inDays;
    
    if (ageInDays < 0) {
      return 'Before birth'; // This shouldn't happen in normal cases
    } else if (ageInDays < 30) {
      return '$ageInDays day${ageInDays == 1 ? '' : 's'}';
    } else if (ageInDays < 365) {
      final months = (ageInDays / 30).round();
      return '$months month${months == 1 ? '' : 's'}';
    } else {
      final years = (ageInDays / 365).floor();
      final remainingDays = ageInDays % 365;
      final months = (remainingDays / 30).round();
      
      if (months == 0) {
        return '$years year${years == 1 ? '' : 's'}';
      } else {
        return '$years year${years == 1 ? '' : 's'} $months month${months == 1 ? '' : 's'}';
      }
    }
  }

  MilestoneModel copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? achievedDate,
    MilestoneCategory? category,
    String? notes,
    List<String>? photos,
    String? userId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MilestoneModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      achievedDate: achievedDate ?? this.achievedDate,
      category: category ?? this.category,
      notes: notes ?? this.notes,
      photos: photos ?? this.photos,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'achievedDate': achievedDate.toIso8601String(),
      'category': category.name,
      'notes': notes,
      'photos': photos,
      'userId': userId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory MilestoneModel.fromJson(Map<String, dynamic> json) {
    return MilestoneModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      achievedDate: DateTime.parse(json['achievedDate']),
      category: MilestoneCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => MilestoneCategory.other,
      ),
      notes: json['notes'],
      photos: List<String>.from(json['photos'] ?? []),
      userId: json['userId'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        achievedDate,
        category,
        notes,
        photos,
        userId,
        createdAt,
        updatedAt,
      ];
}

// Predefined milestone templates for suggestions
class MilestoneTemplate {
  final String title;
  final String description;
  final MilestoneCategory category;
  final int? typicalAgeInDays; // null for flexible timing

  const MilestoneTemplate({
    required this.title,
    required this.description,
    required this.category,
    this.typicalAgeInDays,
  });

  static const List<MilestoneTemplate> predefinedMilestones = [
    // Physical Milestones
    MilestoneTemplate(
      title: 'First Smile',
      description: 'Baby smiled for the first time',
      category: MilestoneCategory.physical,
      typicalAgeInDays: 42, // ~6 weeks
    ),
    MilestoneTemplate(
      title: 'Holds Head Up',
      description: 'Can hold head up independently during tummy time',
      category: MilestoneCategory.physical,
      typicalAgeInDays: 60, // ~2 months
    ),
    MilestoneTemplate(
      title: 'Rolls Over',
      description: 'Rolled from back to front or front to back',
      category: MilestoneCategory.physical,
      typicalAgeInDays: 120, // ~4 months
    ),
    MilestoneTemplate(
      title: 'Sits Without Support',
      description: 'Can sit up without assistance',
      category: MilestoneCategory.physical,
      typicalAgeInDays: 180, // ~6 months
    ),
    MilestoneTemplate(
      title: 'Crawls',
      description: 'Started crawling or scooting around',
      category: MilestoneCategory.physical,
      typicalAgeInDays: 270, // ~9 months
    ),
    MilestoneTemplate(
      title: 'Stands With Support',
      description: 'Can stand while holding onto furniture or hands',
      category: MilestoneCategory.physical,
      typicalAgeInDays: 300, // ~10 months
    ),
    MilestoneTemplate(
      title: 'First Steps',
      description: 'Took first independent steps',
      category: MilestoneCategory.physical,
      typicalAgeInDays: 365, // ~12 months
    ),
    MilestoneTemplate(
      title: 'Walks Independently',
      description: 'Walking confidently without support',
      category: MilestoneCategory.physical,
      typicalAgeInDays: 450, // ~15 months
    ),

    // Cognitive Milestones
    MilestoneTemplate(
      title: 'Recognizes Parents',
      description: 'Shows clear recognition of parents/caregivers',
      category: MilestoneCategory.cognitive,
      typicalAgeInDays: 90, // ~3 months
    ),
    MilestoneTemplate(
      title: 'Follows Objects',
      description: 'Tracks moving objects with eyes',
      category: MilestoneCategory.cognitive,
      typicalAgeInDays: 60, // ~2 months
    ),
    MilestoneTemplate(
      title: 'Plays Peek-a-Boo',
      description: 'Enjoys and participates in peek-a-boo games',
      category: MilestoneCategory.cognitive,
      typicalAgeInDays: 240, // ~8 months
    ),
    MilestoneTemplate(
      title: 'Object Permanence',
      description: 'Understands objects exist when hidden',
      category: MilestoneCategory.cognitive,
      typicalAgeInDays: 270, // ~9 months
    ),

    // Communication Milestones
    MilestoneTemplate(
      title: 'First Coo',
      description: 'Made first cooing sounds',
      category: MilestoneCategory.communication,
      typicalAgeInDays: 60, // ~2 months
    ),
    MilestoneTemplate(
      title: 'Babbles',
      description: 'Started babbling (ba-ba, da-da sounds)',
      category: MilestoneCategory.communication,
      typicalAgeInDays: 180, // ~6 months
    ),
    MilestoneTemplate(
      title: 'First Word',
      description: 'Said first recognizable word',
      category: MilestoneCategory.communication,
      typicalAgeInDays: 365, // ~12 months
    ),
    MilestoneTemplate(
      title: 'Responds to Name',
      description: 'Turns head or looks when name is called',
      category: MilestoneCategory.communication,
      typicalAgeInDays: 210, // ~7 months
    ),
    MilestoneTemplate(
      title: 'Waves Bye-Bye',
      description: 'Waves goodbye when prompted',
      category: MilestoneCategory.communication,
      typicalAgeInDays: 270, // ~9 months
    ),

    // Social Milestones
    MilestoneTemplate(
      title: 'Social Smile',
      description: 'Smiles in response to others',
      category: MilestoneCategory.social,
      typicalAgeInDays: 42, // ~6 weeks
    ),
    MilestoneTemplate(
      title: 'First Laugh',
      description: 'Laughed out loud for the first time',
      category: MilestoneCategory.social,
      typicalAgeInDays: 120, // ~4 months
    ),
    MilestoneTemplate(
      title: 'Stranger Anxiety',
      description: 'Shows wariness or shyness around strangers',
      category: MilestoneCategory.social,
      typicalAgeInDays: 210, // ~7 months
    ),
    MilestoneTemplate(
      title: 'Separation Anxiety',
      description: 'Gets upset when parent/caregiver leaves',
      category: MilestoneCategory.social,
      typicalAgeInDays: 240, // ~8 months
    ),
  ];

  // Get milestones for a specific category
  static List<MilestoneTemplate> getMilestonesForCategory(MilestoneCategory category) {
    return predefinedMilestones.where((m) => m.category == category).toList();
  }

  // Get age-appropriate milestones (within 2 months of expected age)
  static List<MilestoneTemplate> getAgeAppropriateMilestones(int babyAgeInDays) {
    return predefinedMilestones.where((m) {
      if (m.typicalAgeInDays == null) return true;
      final ageDifference = (babyAgeInDays - m.typicalAgeInDays!).abs();
      return ageDifference <= 60; // Within 2 months
    }).toList();
  }
}