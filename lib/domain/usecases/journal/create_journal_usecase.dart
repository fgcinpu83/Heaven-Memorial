import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../core/errors/failures.dart';
import '../../entities/journal_entity.dart';
import '../../repositories/journal_repository.dart';

class CreateJournalUseCase {
  const CreateJournalUseCase(this._repository);
  final JournalRepository _repository;

  Future<Either<Failure, JournalEntity>> call(CreateJournalParams params) {
    return _repository.createJournal(
      userId: params.userId,
      content: params.content,
      moodScore: params.moodScore,
      tags: params.tags,
      imageUrls: params.imageUrls,
      audioUrl: params.audioUrl,
    );
  }
}

class CreateJournalParams extends Equatable {
  const CreateJournalParams({
    required this.userId,
    required this.content,
    this.moodScore,
    this.tags,
    this.imageUrls,
    this.audioUrl,
  });

  final String userId;
  final String content;
  final int? moodScore;
  final List<String>? tags;
  final List<String>? imageUrls;
  final String? audioUrl;

  @override
  List<Object?> get props =>
      [userId, content, moodScore, tags, imageUrls, audioUrl];
}
