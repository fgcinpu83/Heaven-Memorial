import 'package:dartz/dartz.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/mood_entity.dart';
import '../../domain/repositories/mood_repository.dart';
import '../datasources/remote/supabase_mood_datasource.dart';

class MoodRepositoryImpl implements MoodRepository {
  MoodRepositoryImpl(this._remote, this._network);

  final SupabaseMoodDatasource _remote;
  final NetworkInfo _network;

  @override
  Future<Either<Failure, MoodEntity>> saveMood({
    required String userId,
    required int moodScore,
    String? note,
  }) async {
    if (!await _network.isConnected) return const Left(NetworkFailure());
    try {
      final model =
          await _remote.saveMood(userId: userId, moodScore: moodScore, note: note);
      return Right(model.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, List<MoodEntity>>> getMoodHistory({
    required String userId,
    int limitDays = 30,
  }) async {
    if (!await _network.isConnected) return const Left(NetworkFailure());
    try {
      final models =
          await _remote.getMoodHistory(userId: userId, limitDays: limitDays);
      return Right(models.map((m) => m.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, MoodEntity?>> getTodayMood(String userId) async {
    if (!await _network.isConnected) return const Right(null);
    try {
      final model = await _remote.getTodayMood(userId);
      return Right(model?.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }
}
