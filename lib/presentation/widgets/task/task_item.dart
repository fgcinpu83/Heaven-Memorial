import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/utils/date_utils.dart';
import '../../../domain/entities/task_entity.dart';
import '../../providers/task_provider.dart';

class TaskItem extends ConsumerWidget {
  const TaskItem({
    super.key,
    required this.task,
    this.onDelete,
  });

  final TaskEntity task;
  final VoidCallback? onDelete;

  Color _priorityColor(TaskPriority p) {
    switch (p) {
      case TaskPriority.high:
        return AppColors.error;
      case TaskPriority.medium:
        return AppColors.accent;
      case TaskPriority.low:
        return AppColors.success;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Priority indicator
          Container(
            width: 3,
            height: 48,
            decoration: BoxDecoration(
              color: _priorityColor(task.priority),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),

          // Checkbox
          Checkbox(
            value: task.isCompleted,
            onChanged: (_) {
              HapticFeedback.selectionClick();
              ref
                  .read(taskNotifierProvider.notifier)
                  .toggleComplete(task.id, !task.isCompleted);
            },
            activeColor: AppColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          ),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  task.title,
                  style: AppTextStyles.bodyMedium.copyWith(
                    decoration:
                        task.isCompleted ? TextDecoration.lineThrough : null,
                    color: task.isCompleted
                        ? AppColors.textHint
                        : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    if (task.category != null)
                      _Chip(
                        label: task.category!,
                        color: AppColors.primary.withOpacity(0.15),
                        textColor: AppColors.primary,
                      ),
                    if (task.dueDate != null) ...[
                      const SizedBox(width: 6),
                      _Chip(
                        label: AppDateUtils.formatShort(task.dueDate!),
                        color: _isDueSoon(task.dueDate!)
                            ? AppColors.error.withOpacity(0.12)
                            : AppColors.divider,
                        textColor: _isDueSoon(task.dueDate!)
                            ? AppColors.error
                            : AppColors.textSecondary,
                        icon: Icons.calendar_today_outlined,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          // Delete
          if (onDelete != null)
            GestureDetector(
              onTap: onDelete,
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(Icons.delete_outline_rounded,
                    size: 18, color: AppColors.textHint),
              ),
            ),
        ],
      ),
    );
  }

  bool _isDueSoon(DateTime due) {
    final diff = due.difference(DateTime.now()).inDays;
    return diff <= 1 && !task.isCompleted;
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.color,
    required this.textColor,
    this.icon,
  });

  final String label;
  final Color color;
  final Color textColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 10, color: textColor),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(color: textColor),
          ),
        ],
      ),
    );
  }
}
