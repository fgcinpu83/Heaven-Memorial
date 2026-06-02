import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/supabase_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../../models/task_model.dart';

class SupabaseTaskDatasource {
  SupabaseTaskDatasource(this._client);

  final SupabaseClient _client;

  Future<TaskModel> createTask({
    required String userId,
    required String title,
    String? category,
    String priority = 'medium',
    DateTime? dueDate,
  }) async {
    try {
      final data = await _client
          .from(SupabaseConstants.tasksTable)
          .insert({
            SupabaseConstants.colUserId: userId,
            SupabaseConstants.colTitle: title,
            if (category != null) SupabaseConstants.colCategory: category,
            SupabaseConstants.colPriority: priority,
            if (dueDate != null)
              SupabaseConstants.colDueDate: dueDate.toIso8601String(),
          })
          .select()
          .single();

      return TaskModel.fromJson(data);
    } catch (e) {
      throw ServerException(message: 'Create task error: $e');
    }
  }

  Future<List<TaskModel>> getTasks(String userId) async {
    try {
      final data = await _client
          .from(SupabaseConstants.tasksTable)
          .select()
          .eq(SupabaseConstants.colUserId, userId)
          .order(SupabaseConstants.colCreatedAt, ascending: false);

      return (data as List<dynamic>)
          .map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ServerException(message: 'Get tasks error: $e');
    }
  }

  Future<TaskModel> updateTask({
    required String id,
    String? title,
    String? category,
    String? priority,
    bool? isCompleted,
    DateTime? dueDate,
  }) async {
    try {
      final updates = <String, dynamic>{
        if (title != null) SupabaseConstants.colTitle: title,
        if (category != null) SupabaseConstants.colCategory: category,
        if (priority != null) SupabaseConstants.colPriority: priority,
        if (isCompleted != null) SupabaseConstants.colIsCompleted: isCompleted,
        if (dueDate != null)
          SupabaseConstants.colDueDate: dueDate.toIso8601String(),
      };

      final data = await _client
          .from(SupabaseConstants.tasksTable)
          .update(updates)
          .eq(SupabaseConstants.colId, id)
          .select()
          .single();

      return TaskModel.fromJson(data);
    } catch (e) {
      throw ServerException(message: 'Update task error: $e');
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await _client
          .from(SupabaseConstants.tasksTable)
          .delete()
          .eq(SupabaseConstants.colId, id);
    } catch (e) {
      throw ServerException(message: 'Delete task error: $e');
    }
  }

  /// Returns a realtime stream of the user's tasks.
  Stream<List<TaskModel>> watchTasks(String userId) {
    return _client
        .from(SupabaseConstants.tasksTable)
        .stream(primaryKey: [SupabaseConstants.colId])
        .eq(SupabaseConstants.colUserId, userId)
        .order(SupabaseConstants.colCreatedAt, ascending: false)
        .map((rows) => rows
            .map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
            .toList());
  }
}
