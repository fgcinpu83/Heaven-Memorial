import 'package:dartz/dartz.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/audio_entity.dart';
import '../../domain/repositories/audio_repository.dart';
import '../datasources/remote/supabase_audio_datasource.dart';

class AudioRepositoryImpl implements AudioRepository {
  AudioRepositoryImpl(this._remote, this._network);

  final SupabaseAudioDatasource _remote;
  final NetworkInfo _network;

  @override
  Future<Either<Failure, List<AudioEntity>>> getAudios({
    bool includePremium = false,
  }) async {
    if (!await _network.isConnected) return const Left(NetworkFailure());
    try {
      final models = await _remote.getAudios(includePremium: includePremium);
      return Right(models.map((m) => m.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, List<AudioEntity>>> getAudiosByCategory(
      String category) async {
    if (!await _network.isConnected) return const Left(NetworkFailure());
    try {
      final models = await _remote.getAudiosByCategory(category);
      return Right(models.map((m) => m.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, AudioEntity>> getAudioById(String id) async {
    if (!await _network.isConnected) return const Left(NetworkFailure());
    try {
      final model = await _remote.getAudioById(id);
      return Right(model.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }
}
