import 'package:equatable/equatable.dart';

enum TaskPriority { low, medium, high }

class TaskEntity extends Equatable {
  const TaskEntity({
    required this.id,
    required this.userId,
    required this.title,
    this.category,
    this.priority = TaskPriority.medium,
    this.isCompleted = false,
    this.dueDate,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String title;
  final String? category;
  final TaskPriority priority;
  final bool isCompleted;
  final DateTime? dueDate;
  final DateTime createdAt;

  TaskEntity copyWith({
    String? id,
    String? userId,
    String? title,
    String? category,
    TaskPriority? priority,
    bool? isCompleted,
    DateTime? dueDate,
    DateTime? createdAt,
  }) {
    return TaskEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      dueDate: dueDate ?? this.dueDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props =>
      [id, userId, title, category, priority, isCompleted, dueDate, createdAt];
}
