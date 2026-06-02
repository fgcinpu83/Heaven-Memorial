import 'package:dartz/dartz.dart';

import '../../../core/errors/failures.dart';
import '../../repositories/journal_repository.dart';

class DeleteJournalUseCase {
  const DeleteJournalUseCase(this._repository);
  final JournalRepository _repository;

  Future<Either<Failure, void>> call(String journalId) =>
      _repository.deleteJournal(journalId);
}
