import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../core/errors/failures.dart';
import '../../entities/task_entity.dart';
import '../../repositories/task_repository.dart';

class UpdateTaskUseCase {
  const UpdateTaskUseCase(this._repository);
  final TaskRepository _repository;

  Future<Either<Failure, TaskEntity>> call(UpdateTaskParams params) {
    return _repository.updateTask(
      id: params.id,
      title: params.title,
      category: params.category,
      priority: params.priority,
      isCompleted: params.isCompleted,
      dueDate: params.dueDate,
    );
  }
}

class UpdateTaskParams extends Equatable {
  const UpdateTaskParams({
    required this.id,
    this.title,
    this.category,
    this.priority,
    this.isCompleted,
    this.dueDate,
  });

  final String id;
  final String? title;
  final String? category;
  final TaskPriority? priority;
  final bool? isCompleted;
  final DateTime? dueDate;

  @override
  List<Object?> get props =>
      [id, title, category, priority, isCompleted, dueDate];
}
