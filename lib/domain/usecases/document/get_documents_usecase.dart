import 'package:dartz/dartz.dart';

import '../../../core/errors/failures.dart';
import '../../entities/document_entity.dart';
import '../../repositories/document_repository.dart';

class GetDocumentsUseCase {
  const GetDocumentsUseCase(this._repository);
  final DocumentRepository _repository;

  Future<Either<Failure, List<DocumentEntity>>> call(String userId) =>
      _repository.getDocuments(userId);
}
