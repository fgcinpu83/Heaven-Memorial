import 'package:dartz/dartz.dart';

import '../../../core/errors/failures.dart';
import '../../entities/task_entity.dart';
import '../../repositories/task_repository.dart';

class GetTasksUseCase {
  const GetTasksUseCase(this._repository);
  final TaskRepository _repository;

  Future<Either<Failure, List<TaskEntity>>> call(String userId) =>
      _repository.getTasks(userId);
}
