import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/journal_entity.dart';

abstract class JournalRepository {
  /// Creates a journal entry. Returns the saved entity.
  Future<Either<Failure, JournalEntity>> createJournal({
    required String userId,
    required String content,
    int? moodScore,
    List<String>? tags,
    List<String>? imageUrls,
    String? audioUrl,
  });

  /// Returns a paginated list of journals for [userId].
  Future<Either<Failure, List<JournalEntity>>> getJournals({
    required String userId,
    int page = 0,
    int pageSize = 15,
  });

  /// Returns a single journal entry by [id].
  Future<Either<Failure, JournalEntity>> getJournalById(String id);

  /// Updates an existing journal entry.
  Future<Either<Failure, JournalEntity>> updateJournal({
    required String id,
    String? content,
    int? moodScore,
    List<String>? tags,
    List<String>? imageUrls,
    String? audioUrl,
  });

  /// Permanently deletes a journal entry.
  Future<Either<Failure, void>> deleteJournal(String id);

  /// Returns cached (offline) journals from Hive.
  Future<Either<Failure, List<JournalEntity>>> getCachedJournals(
      String userId);

  /// Caches journals to Hive for offline access.
  Future<Either<Failure, void>> cacheJournals(List<JournalEntity> journals);
}
