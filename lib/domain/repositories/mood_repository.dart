import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/mood_entity.dart';

abstract class MoodRepository {
  /// Saves a mood entry.
  Future<Either<Failure, MoodEntity>> saveMood({
    required String userId,
    required int moodScore,
    String? note,
  });

  /// Returns mood history for [userId] ordered by most recent.
  Future<Either<Failure, List<MoodEntity>>> getMoodHistory({
    required String userId,
    int limitDays = 30,
  });

  /// Returns today's mood entry, or null if not yet recorded.
  Future<Either<Failure, MoodEntity?>> getTodayMood(String userId);
}
