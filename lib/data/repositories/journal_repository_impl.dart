import 'package:dartz/dartz.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/journal_entity.dart';
import '../../domain/repositories/journal_repository.dart';
import '../datasources/local/hive_datasource.dart';
import '../datasources/remote/supabase_journal_datasource.dart';
import '../models/journal_model.dart';

class JournalRepositoryImpl implements JournalRepository {
  JournalRepositoryImpl(this._remote, this._local, this._network);

  final SupabaseJournalDatasource _remote;
  final HiveDatasource _local;
  final NetworkInfo _network;

  @override
  Future<Either<Failure, JournalEntity>> createJournal({
    required String userId,
    required String content,
    int? moodScore,
    List<String>? tags,
    List<String>? imageUrls,
    String? audioUrl,
  }) async {
    if (!await _network.isConnected) return const Left(NetworkFailure());
    try {
      final model = await _remote.createJournal(
        userId: userId,
        content: content,
        moodScore: moodScore,
        tags: tags,
        imageUrls: imageUrls,
        audioUrl: audioUrl,
      );
      return Right(model.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, List<JournalEntity>>> getJournals({
    required String userId,
    int page = 0,
    int pageSize = 15,
  }) async {
    if (!await _network.isConnected) {
      return getCachedJournals(userId);
    }
    try {
      final models =
          await _remote.getJournals(userId: userId, page: page, pageSize: pageSize);
      final entities = models.map((m) => m.toEntity()).toList();
      // Cache first page
      if (page == 0) {
        await cacheJournals(entities);
      }
      return Right(entities);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, JournalEntity>> getJournalById(String id) async {
    if (!await _network.isConnected) return const Left(NetworkFailure());
    try {
      final model = await _remote.getJournalById(id);
      return Right(model.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, JournalEntity>> updateJournal({
    required String id,
    String? content,
    int? moodScore,
    List<String>? tags,
    List<String>? imageUrls,
    String? audioUrl,
  }) async {
    if (!await _network.isConnected) return const Left(NetworkFailure());
    try {
      final model = await _remote.updateJournal(
        id: id,
        content: content,
        moodScore: moodScore,
        tags: tags,
        imageUrls: imageUrls,
        audioUrl: audioUrl,
      );
      return Right(model.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteJournal(String id) async {
    if (!await _network.isConnected) return const Left(NetworkFailure());
    try {
      await _remote.deleteJournal(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, List<JournalEntity>>> getCachedJournals(
      String userId) async {
    try {
      final raw = _local.getCachedJournals(userId);
      final entities = raw
          .map((e) => JournalModel.fromJson(e).toEntity())
          .toList();
      return Right(entities);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> cacheJournals(
      List<JournalEntity> journals) async {
    try {
      final maps = journals
          .map((e) => {
                'id': e.id,
                'user_id': e.userId,
                'content': e.content,
                'mood_score': e.moodScore,
                'tags': e.tags,
                'image_urls': e.imageUrls,
                'audio_url': e.audioUrl,
                'created_at': e.createdAt.toIso8601String(),
                'updated_at': e.updatedAt?.toIso8601String(),
              })
          .toList();
      if (journals.isNotEmpty) {
        await _local.cacheJournals(journals.first.userId, maps);
      }
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    }
  }
}
