import 'package:equatable/equatable.dart';

class SleepModel extends Equatable {
  final String id;
  final DateTime startTime;
  final DateTime? endTime;
  final String? notes;
  final String userId;

  const SleepModel({
    required this.id,
    required this.startTime,
    this.endTime,
    this.notes,
    required this.userId,
  });

  // Calculate duration in minutes
  int? get durationInMinutes {
    if (endTime != null) {
      return endTime!.difference(startTime).inMinutes;
    }
    return null;
  }

  bool get isOngoing => endTime == null;

  SleepModel copyWith({
    String? id,
    DateTime? startTime,
    DateTime? endTime,
    String? notes,
    String? userId,
  }) {
    return SleepModel(
      id: id ?? this.id,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      notes: notes ?? this.notes,
      userId: userId ?? this.userId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'notes': notes,
      'userId': userId,
    };
  }

  factory SleepModel.fromJson(Map<String, dynamic> json) {
    return SleepModel(
      id: json['id'],
      startTime: DateTime.parse(json['startTime']),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      notes: json['notes'],
      userId: json['userId'],
    );
  }

  @override
  List<Object?> get props => [id, startTime, endTime, notes, userId];
}