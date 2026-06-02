import 'package:dartz/dartz.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/local/hive_datasource.dart';
import '../datasources/remote/supabase_task_datasource.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  TaskRepositoryImpl(this._remote, this._local, this._network);

  final SupabaseTaskDatasource _remote;
  final HiveDatasource _local;
  final NetworkInfo _network;

  @override
  Future<Either<Failure, TaskEntity>> createTask({
    required String userId,
    required String title,
    String? category,
    TaskPriority priority = TaskPriority.medium,
    DateTime? dueDate,
  }) async {
    if (!await _network.isConnected) return const Left(NetworkFailure());
    try {
      final model = await _remote.createTask(
        userId: userId,
        title: title,
        category: category,
        priority: TaskModelX.priorityToString(priority),
        dueDate: dueDate,
      );
      return Right(model.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, List<TaskEntity>>> getTasks(String userId) async {
    if (!await _network.isConnected) {
      return getCachedTasks(userId);
    }
    try {
      final models = await _remote.getTasks(userId);
      final entities = models.map((m) => m.toEntity()).toList();
      await cacheTasks(entities);
      return Right(entities);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, TaskEntity>> updateTask({
    required String id,
    String? title,
    String? category,
    TaskPriority? priority,
    bool? isCompleted,
    DateTime? dueDate,
  }) async {
    if (!await _network.isConnected) return const Left(NetworkFailure());
    try {
      final model = await _remote.updateTask(
        id: id,
        title: title,
        category: category,
        priority:
            priority != null ? TaskModelX.priorityToString(priority) : null,
        isCompleted: isCompleted,
        dueDate: dueDate,
      );
      return Right(model.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTask(String id) async {
    if (!await _network.isConnected) return const Left(NetworkFailure());
    try {
      await _remote.deleteTask(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Stream<List<TaskEntity>> watchTasks(String userId) {
    return _remote.watchTasks(userId).map(
          (models) => models.map((m) => m.toEntity()).toList(),
        );
  }

  @override
  Future<Either<Failure, void>> cacheTasks(List<TaskEntity> tasks) async {
    try {
      if (tasks.isEmpty) return const Right(null);
      final maps = tasks
          .map((e) => {
                'id': e.id,
                'user_id': e.userId,
                'title': e.title,
                'category': e.category,
                'priority': TaskModelX.priorityToString(e.priority),
                'is_completed': e.isCompleted,
                'due_date': e.dueDate?.toIso8601String(),
                'created_at': e.createdAt.toIso8601String(),
              })
          .toList();
      await _local.cacheTasks(tasks.first.userId, maps);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, List<TaskEntity>>> getCachedTasks(
      String userId) async {
    try {
      final raw = _local.getCachedTasks(userId);
      return Right(raw.map((e) => TaskModel.fromJson(e).toEntity()).toList());
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    }
  }
}
