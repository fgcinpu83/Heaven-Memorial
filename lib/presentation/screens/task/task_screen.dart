import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/extensions/context_extension.dart';
import '../../../core/utils/validators.dart';
import '../../providers/task_provider.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/loading_overlay.dart';
import '../../widgets/task/task_item.dart';

class TaskScreen extends ConsumerStatefulWidget {
  const TaskScreen({super.key});

  @override
  ConsumerState<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends ConsumerState<TaskScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(taskNotifierProvider.notifier).loadTasks();
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _showCreateSheet() {
    final titleCtrl = TextEditingController();
    String? category;
    TaskPriority priority = TaskPriority.medium;
    DateTime? dueDate;
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('New Task', style: AppTextStyles.headlineMedium),
                const SizedBox(height: 16),
                TextFormField(
                  controller: titleCtrl,
                  validator: Validators.taskTitle,
                  decoration: const InputDecoration(hintText: 'Task title'),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 12),

                // Category
                DropdownButtonFormField<String>(
                  decoration:
                      const InputDecoration(labelText: 'Category'),
                  items: AppConstants.taskCategories
                      .map((c) => DropdownMenuItem(
                          value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setModal(() => category = v),
                ),
                const SizedBox(height: 12),

                // Priority
                Text('Priority', style: AppTextStyles.labelMedium),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: TaskPriority.values.map((p) {
                    final labels = {
                      TaskPriority.low: 'Low',
                      TaskPriority.medium: 'Medium',
                      TaskPriority.high: 'High'
                    };
                    return ChoiceChip(
                      label: Text(labels[p]!),
                      selected: priority == p,
                      onSelected: (_) => setModal(() => priority = p),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),

                // Due date
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today_outlined,
                      size: 20),
                  title: Text(
                    dueDate == null
                        ? 'Add due date'
                        : '${dueDate!.day}/${dueDate!.month}/${dueDate!.year}',
                    style: AppTextStyles.bodyMedium,
                  ),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now()
                          .add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setModal(() => dueDate = picked);
                    }
                  },
                ),
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      Navigator.pop(ctx);
                      final ok = await ref
                          .read(taskNotifierProvider.notifier)
                          .createTask(
                            title: titleCtrl.text.trim(),
                            category: category,
                            priority: priority,
                            dueDate: dueDate,
                          );
                      if (!ok && mounted) {
                        context.showErrorSnackBar(
                            'Failed to create task');
                      }
                    },
                    child: const Text('Add Task'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(taskNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        bottom: TabBar(
          controller: _tabs,
          tabs: [
            Tab(text: 'Pending (${state.pending.length})'),
            Tab(text: 'Done (${state.completed.length})'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateSheet,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
      body: state.isLoading
          ? const Padding(
              padding: EdgeInsets.all(16),
              child: LoadingList(itemCount: 5),
            )
          : TabBarView(
              controller: _tabs,
              children: [
                // Pending
                state.pending.isEmpty
                    ? EmptyStateWidget(
                        icon: Icons.check_circle_outline_rounded,
                        title: 'No pending tasks',
                        subtitle: 'Add your first task with the + button',
                        actionLabel: 'Add Task',
                        onAction: _showCreateSheet,
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(
                            top: 8, bottom: 100),
                        itemCount: state.pending.length,
                        itemBuilder: (_, i) => TaskItem(
                          task: state.pending[i],
                          onDelete: () => ref
                              .read(taskNotifierProvider.notifier)
                              .deleteTask(state.pending[i].id),
                        ),
                      ),

                // Completed
                state.completed.isEmpty
                    ? const EmptyStateWidget(
                        icon: Icons.check_box_outlined,
                        title: 'No completed tasks yet',
                        subtitle:
                            'Complete a task and it will appear here',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(
                            top: 8, bottom: 100),
                        itemCount: state.completed.length,
                        itemBuilder: (_, i) =>
                            TaskItem(task: state.completed[i]),
                      ),
              ],
            ),
    );
  }
}
