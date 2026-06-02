import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../core/errors/failures.dart';
import '../../entities/mood_entity.dart';
import '../../repositories/mood_repository.dart';

class SaveMoodUseCase {
  const SaveMoodUseCase(this._repository);
  final MoodRepository _repository;

  Future<Either<Failure, MoodEntity>> call(SaveMoodParams params) {
    return _repository.saveMood(
      userId: params.userId,
      moodScore: params.moodScore,
      note: params.note,
    );
  }
}

class SaveMoodParams extends Equatable {
  const SaveMoodParams({
    required this.userId,
    required this.moodScore,
    this.note,
  });

  final String userId;
  final int moodScore;
  final String? note;

  @override
  List<Object?> get props => [userId, moodScore, note];
}
