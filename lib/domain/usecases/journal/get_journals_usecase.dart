import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../core/errors/failures.dart';
import '../../entities/journal_entity.dart';
import '../../repositories/journal_repository.dart';

class GetJournalsUseCase {
  const GetJournalsUseCase(this._repository);
  final JournalRepository _repository;

  Future<Either<Failure, List<JournalEntity>>> call(GetJournalsParams params) {
    return _repository.getJournals(
      userId: params.userId,
      page: params.page,
      pageSize: params.pageSize,
    );
  }
}

class GetJournalsParams extends Equatable {
  const GetJournalsParams({
    required this.userId,
    this.page = 0,
    this.pageSize = 15,
  });

  final String userId;
  final int page;
  final int pageSize;

  @override
  List<Object> get props => [userId, page, pageSize];
}
