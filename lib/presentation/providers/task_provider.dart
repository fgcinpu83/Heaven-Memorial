import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/task_entity.dart';
import '../../domain/usecases/task/create_task_usecase.dart';
import '../../domain/usecases/task/get_tasks_usecase.dart';
import '../../domain/usecases/task/update_task_usecase.dart';
import '../../injection/injection_container.dart';

class TaskState {
  const TaskState({
    this.tasks = const [],
    this.isLoading = false,
    this.error,
  });

  final List<TaskEntity> tasks;
  final bool isLoading;
  final String? error;

  List<TaskEntity> get pending =>
      tasks.where((t) => !t.isCompleted).toList();
  List<TaskEntity> get completed =>
      tasks.where((t) => t.isCompleted).toList();

  TaskState copyWith({
    List<TaskEntity>? tasks,
    bool? isLoading,
    String? error,
  }) {
    return TaskState(
      tasks: tasks ?? this.tasks,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class TaskNotifier extends StateNotifier<TaskState> {
  TaskNotifier() : super(const TaskState());

  String? get _userId => Supabase.instance.client.auth.currentUser?.id;

  Future<void> loadTasks() async {
    final userId = _userId;
    if (userId == null) return;

    state = state.copyWith(isLoading: true);
    final result = await sl<GetTasksUseCase>().call(userId);

    result.fold(
      (f) => state = state.copyWith(isLoading: false, error: f.message),
      (tasks) => state = state.copyWith(tasks: tasks, isLoading: false),
    );
  }

  Future<bool> createTask({
    required String title,
    String? category,
    TaskPriority priority = TaskPriority.medium,
    DateTime? dueDate,
  }) async {
    final userId = _userId;
    if (userId == null) return false;

    state = state.copyWith(isLoading: true);
    final result = await sl<CreateTaskUseCase>().call(
      CreateTaskParams(
        userId: userId,
        title: title,
        category: category,
        priority: priority,
        dueDate: dueDate,
      ),
    );

    return result.fold(
      (f) {
        state = state.copyWith(isLoading: false, error: f.message);
        return false;
      },
      (task) {
        state = state.copyWith(
          tasks: [task, ...state.tasks],
          isLoading: false,
        );
        return true;
      },
    );
  }

  Future<bool> toggleComplete(TaskEntity task) async {
    // Optimistic update
    final updated = task.copyWith(isCompleted: !task.isCompleted);
    state = state.copyWith(
      tasks: state.tasks.map((t) => t.id == task.id ? updated : t).toList(),
    );

    final result = await sl<UpdateTaskUseCase>().call(
      UpdateTaskParams(id: task.id, isCompleted: updated.isCompleted),
    );

    return result.fold(
      (f) {
        // Rollback
        state = state.copyWith(
          tasks: state.tasks.map((t) => t.id == task.id ? task : t).toList(),
          error: f.message,
        );
        return false;
      },
      (_) => true,
    );
  }

  Future<bool> updateTask(UpdateTaskParams params) async {
    final result = await sl<UpdateTaskUseCase>().call(params);
    return result.fold(
      (f) {
        state = state.copyWith(error: f.message);
        return false;
      },
      (updated) {
        state = state.copyWith(
          tasks:
              state.tasks.map((t) => t.id == updated.id ? updated : t).toList(),
        );
        return true;
      },
    );
  }

  void clearError() => state = state.copyWith(error: null);
}

final taskNotifierProvider =
    StateNotifierProvider<TaskNotifier, TaskState>((ref) => TaskNotifier());
