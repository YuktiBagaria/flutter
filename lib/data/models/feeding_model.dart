import 'package:equatable/equatable.dart';

enum FeedingType { leftBreast, rightBreast, both, bottle }

class FeedingModel extends Equatable {
  final String id;
  final DateTime timestamp;
  final FeedingType type;
  final int duration; // in minutes
  final double? amount; // for bottle feeding in ml
  final String? notes;
  final String userId;

  const FeedingModel({
    required this.id,
    required this.timestamp,
    required this.type,
    required this.duration,
    this.amount,
    this.notes,
    required this.userId,
  });

  FeedingModel copyWith({
    String? id,
    DateTime? timestamp,
    FeedingType? type,
    int? duration,
    double? amount,
    String? notes,
    String? userId,
  }) {
    return FeedingModel(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      type: type ?? this.type,
      duration: duration ?? this.duration,
      amount: amount ?? this.amount,
      notes: notes ?? this.notes,
      userId: userId ?? this.userId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'type': type.name,
      'duration': duration,
      'amount': amount,
      'notes': notes,
      'userId': userId,
    };
  }

  factory FeedingModel.fromJson(Map<String, dynamic> json) {
    return FeedingModel(
      id: json['id'],
      timestamp: DateTime.parse(json['timestamp']),
      type: FeedingType.values.firstWhere((e) => e.name == json['type']),
      duration: json['duration'],
      amount: json['amount']?.toDouble(),
      notes: json['notes'],
      userId: json['userId'],
    );
  }

  @override
  List<Object?> get props => [id, timestamp, type, duration, amount, notes, userId];
}