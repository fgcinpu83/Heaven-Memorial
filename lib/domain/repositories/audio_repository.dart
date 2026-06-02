import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/audio_entity.dart';

abstract class AudioRepository {
  /// Returns all audio tracks, filtered by premium status.
  Future<Either<Failure, List<AudioEntity>>> getAudios({
    bool includePremium = false,
  });

  /// Returns audio tracks for a specific [category].
  Future<Either<Failure, List<AudioEntity>>> getAudiosByCategory(
      String category);

  /// Returns a single audio track by [id].
  Future<Either<Failure, AudioEntity>> getAudioById(String id);
}
