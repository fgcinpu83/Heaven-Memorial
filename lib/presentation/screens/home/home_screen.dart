import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/utils/date_utils.dart';
import '../../providers/auth_provider.dart';
import '../../providers/journal_provider.dart';
import '../../providers/mood_provider.dart';
import '../../providers/task_provider.dart';
import '../../widgets/common/app_card.dart';
import '../../widgets/common/loading_overlay.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(moodNotifierProvider.notifier).loadHistory();
      ref.read(journalNotifierProvider.notifier).loadJournals(refresh: true);
      ref.read(taskNotifierProvider.notifier).loadTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final moodState = ref.watch(moodNotifierProvider);
    final journalState = ref.watch(journalNotifierProvider);
    final taskState = ref.watch(taskNotifierProvider);

    final greeting = _greeting();
    final name = user?.fullName?.split(' ').first ?? 'Friend';

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await Future.wait([
              ref
                  .read(moodNotifierProvider.notifier)
                  .loadHistory(),
              ref
                  .read(journalNotifierProvider.notifier)
                  .loadJournals(refresh: true),
              ref.read(taskNotifierProvider.notifier).loadTasks(),
            ]);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(greeting,
                              style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textSecondary)),
                          Text(name, style: AppTextStyles.headlineLarge),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => context.push('/profile'),
                      child: const CircleAvatar(
                        radius: 22,
                        backgroundColor: AppColors.primary,
                        child: Icon(Icons.person_rounded,
                            color: Colors.white, size: 22),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  AppDateUtils.formatFull(DateTime.now()),
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.textHint),
                ),
                const SizedBox(height: 28),

                // Today's Mood
                _SectionHeader(
                    title: "Today's Mood",
                    action: 'Track',
                    onAction: () => context.go('/mood')),
                const SizedBox(height: 12),
                moodState.isLoading
                    ? const SkeletonCard(height: 80)
                    : _MoodSummaryCard(
                        score: moodState.todayMood,
                        onTap: () => context.go('/mood'),
                      ),
                const SizedBox(height: 28),

                // Recent Journal
                _SectionHeader(
                    title: 'Recent Journal',
                    action: 'See all',
                    onAction: () => context.go('/journal')),
                const SizedBox(height: 12),
                if (journalState.isLoading)
                  const SkeletonCard(height: 100)
                else if (journalState.journals.isEmpty)
                  AppCard(
                    onTap: () => context.go('/journal'),
                    child: Row(
                      children: [
                        const Icon(Icons.edit_outlined,
                            color: AppColors.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            "Tap to write your first journal entry",
                            style: AppTextStyles.bodyMedium
                                .copyWith(color: AppColors.textSecondary),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  _JournalPreviewCard(
                    content: journalState.journals.first.content,
                    date: journalState.journals.first.createdAt,
                    onTap: () => context.go('/journal'),
                  ),
                const SizedBox(height: 28),

                // Tasks Summary
                _SectionHeader(
                    title: 'Tasks',
                    action: 'View all',
                    onAction: () => context.go('/tasks')),
                const SizedBox(height: 12),
                _TasksSummaryCard(
                  pending: taskState.pending.length,
                  completed: taskState.completed.length,
                  onTap: () => context.go('/tasks'),
                ),
                const SizedBox(height: 28),

                // Quick access
                _SectionHeader(title: 'Quick Access', onAction: null),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _QuickCard(
                      icon: Icons.folder_special_outlined,
                      label: 'Documents',
                      color: AppColors.accent,
                      onTap: () => context.push('/document-vault'),
                    ),
                    const SizedBox(width: 12),
                    _QuickCard(
                      icon: Icons.location_on_outlined,
                      label: 'Nearby Help',
                      color: AppColors.primary,
                      onTap: () => context.push('/nearby-services'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(
      {required this.title, this.action, required this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppTextStyles.headlineSmall),
        if (action != null && onAction != null)
          TextButton(
            onPressed: onAction,
            child: Text(action!, style: AppTextStyles.labelMedium),
          ),
      ],
    );
  }
}

class _MoodSummaryCard extends StatelessWidget {
  const _MoodSummaryCard({required this.score, required this.onTap});
  final int? score;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final emojis = ['😢', '😔', '😐', '🙂', '😊'];
    final labels = ['Very Bad', 'Bad', 'Neutral', 'Good', 'Very Good'];

    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Text(
            score != null ? emojis[score! - 1] : '❓',
            style: const TextStyle(fontSize: 40),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                score != null ? labels[score! - 1] : 'Not logged yet',
                style: AppTextStyles.bodyLarge,
              ),
              Text(
                score != null ? 'Today\'s mood' : 'Tap to log your mood',
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _JournalPreviewCard extends StatelessWidget {
  const _JournalPreviewCard(
      {required this.content, required this.date, required this.onTap});
  final String content;
  final DateTime date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppDateUtils.timeAgo(date),
            style:
                AppTextStyles.labelSmall.copyWith(color: AppColors.textHint),
          ),
          const SizedBox(height: 6),
          Text(
            content.length > 100
                ? '${content.substring(0, 100)}…'
                : content,
            style: AppTextStyles.bodyMedium,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _TasksSummaryCard extends StatelessWidget {
  const _TasksSummaryCard(
      {required this.pending,
      required this.completed,
      required this.onTap});
  final int pending;
  final int completed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          _StatItem(
              label: 'Pending',
              value: pending,
              color: AppColors.primary),
          const SizedBox(width: 24),
          _StatItem(
              label: 'Done',
              value: completed,
              color: AppColors.success),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem(
      {required this.label, required this.value, required this.color});
  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: AppTextStyles.displaySmall.copyWith(color: color),
        ),
        Text(label,
            style: AppTextStyles.bodySmall
                .copyWith(color: AppColors.textSecondary)),
      ],
    );
  }
}

class _QuickCard extends StatelessWidget {
  const _QuickCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppCard(
        onTap: onTap,
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(label, style: AppTextStyles.labelMedium),
          ],
        ),
      ),
    );
  }
}
