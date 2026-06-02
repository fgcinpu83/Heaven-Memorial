import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/task_entity.dart';

abstract class TaskRepository {
  /// Creates a task. Returns the saved entity.
  Future<Either<Failure, TaskEntity>> createTask({
    required String userId,
    required String title,
    String? category,
    TaskPriority priority = TaskPriority.medium,
    DateTime? dueDate,
  });

  /// Returns all tasks for [userId].
  Future<Either<Failure, List<TaskEntity>>> getTasks(String userId);

  /// Updates a task (completion, title, etc.).
  Future<Either<Failure, TaskEntity>> updateTask({
    required String id,
    String? title,
    String? category,
    TaskPriority? priority,
    bool? isCompleted,
    DateTime? dueDate,
  });

  /// Deletes a task by [id].
  Future<Either<Failure, void>> deleteTask(String id);

  /// Returns a realtime stream of tasks for [userId].
  Stream<List<TaskEntity>> watchTasks(String userId);

  /// Caches tasks locally for offline access.
  Future<Either<Failure, void>> cacheTasks(List<TaskEntity> tasks);

  /// Returns cached tasks from Hive.
  Future<Either<Failure, List<TaskEntity>>> getCachedTasks(String userId);
}
