import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/extensions/context_extension.dart';
import '../../../core/utils/date_utils.dart';
import '../../providers/journal_provider.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/loading_overlay.dart';

class JournalDetailScreen extends ConsumerWidget {
  const JournalDetailScreen({super.key, required this.journalId});

  final String journalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final journals = ref.watch(
        journalNotifierProvider.select((s) => s.journals));
    final journal = journals.where((j) => j.id == journalId).firstOrNull;

    if (journal == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const AppErrorWidget(message: 'Journal entry not found.'),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(AppDateUtils.formatDisplay(journal.createdAt)),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () async {
              final ok = await _confirmDelete(context);
              if (ok && context.mounted) {
                await ref
                    .read(journalNotifierProvider.notifier)
                    .deleteJournal(journal.id);
                if (context.mounted) context.pop();
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mood
            if (journal.moodScore != null) ...[
              Row(
                children: [
                  Text(
                    ['😢', '😔', '😐', '🙂', '😊'][journal.moodScore! - 1],
                    style: const TextStyle(fontSize: 28),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    ['Very Bad', 'Bad', 'Neutral', 'Good', 'Very Good']
                        [journal.moodScore! - 1],
                    style: AppTextStyles.labelLarge.copyWith(
                        color: AppColors.moodColor(journal.moodScore!)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],

            // Content
            SelectableText(
              journal.content,
              style: AppTextStyles.bodyLarge.copyWith(height: 1.75),
            ),
            const SizedBox(height: 24),

            // Tags
            if (journal.tags.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: journal.tags
                    .map((t) => Chip(
                          label: Text('#$t'),
                          visualDensity: VisualDensity.compact,
                        ))
                    .toList(),
              ),
            const SizedBox(height: 16),

            Text(
              AppDateUtils.formatFull(journal.createdAt),
              style: AppTextStyles.bodySmall
                  .copyWith(color: AppColors.textHint),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Delete Entry?'),
            content: const Text(
                'This journal entry will be permanently deleted.'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancel')),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Delete',
                    style: TextStyle(color: AppColors.error)),
              ),
            ],
          ),
        ) ??
        false;
  }
}
