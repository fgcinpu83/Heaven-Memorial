import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../core/errors/failures.dart';
import '../../entities/mood_entity.dart';
import '../../repositories/mood_repository.dart';

class GetMoodHistoryUseCase {
  const GetMoodHistoryUseCase(this._repository);
  final MoodRepository _repository;

  Future<Either<Failure, List<MoodEntity>>> call(GetMoodHistoryParams params) {
    return _repository.getMoodHistory(
      userId: params.userId,
      limitDays: params.limitDays,
    );
  }
}

class GetMoodHistoryParams extends Equatable {
  const GetMoodHistoryParams({required this.userId, this.limitDays = 30});

  final String userId;
  final int limitDays;

  @override
  List<Object> get props => [userId, limitDays];
}
