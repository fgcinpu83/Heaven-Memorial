import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../core/errors/failures.dart';
import '../../entities/task_entity.dart';
import '../../repositories/task_repository.dart';

class CreateTaskUseCase {
  const CreateTaskUseCase(this._repository);
  final TaskRepository _repository;

  Future<Either<Failure, TaskEntity>> call(CreateTaskParams params) {
    return _repository.createTask(
      userId: params.userId,
      title: params.title,
      category: params.category,
      priority: params.priority,
      dueDate: params.dueDate,
    );
  }
}

class CreateTaskParams extends Equatable {
  const CreateTaskParams({
    required this.userId,
    required this.title,
    this.category,
    this.priority = TaskPriority.medium,
    this.dueDate,
  });

  final String userId;
  final String title;
  final String? category;
  final TaskPriority priority;
  final DateTime? dueDate;

  @override
  List<Object?> get props => [userId, title, category, priority, dueDate];
}
