import 'package:equatable/equatable.dart';

class MoodEntity extends Equatable {
  const MoodEntity({
    required this.id,
    required this.userId,
    required this.moodScore,
    this.note,
    required this.recordedAt,
  });

  final String id;
  final String userId;

  /// 1 (very bad) – 5 (very good)
  final int moodScore;
  final String? note;
  final DateTime recordedAt;

  @override
  List<Object?> get props => [id, userId, moodScore, note, recordedAt];
}
