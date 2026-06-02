import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/extensions/context_extension.dart';
import '../../../core/utils/validators.dart';
import '../../providers/journal_provider.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/loading_overlay.dart';
import '../../widgets/journal/journal_entry_card.dart';

class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key});

  @override
  ConsumerState<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends ConsumerState<JournalScreen> {
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(journalNotifierProvider.notifier)
          .loadJournals(refresh: true);
    });
    _scrollCtrl.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 200) {
      ref.read(journalNotifierProvider.notifier).loadJournals();
    }
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _createJournal() {
    _showCreateSheet(context);
  }

  void _showCreateSheet(BuildContext context) {
    final contentCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    int? mood;
    final tagCtrl = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.9,
          builder: (_, scrollCtrl) => Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: Form(
              key: formKey,
              child: ListView(
                controller: scrollCtrl,
                children: [
                  Text('New Entry', style: AppTextStyles.headlineMedium),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: contentCtrl,
                    maxLines: 8,
                    minLines: 4,
                    validator: Validators.journalContent,
                    decoration: const InputDecoration(
                      hintText:
                          'Write freely… express everything in your heart.',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('How are you feeling?',
                      style: AppTextStyles.labelLarge),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: List.generate(5, (i) {
                      final s = i + 1;
                      return GestureDetector(
                        onTap: () => setModal(() => mood = s),
                        child: Text(
                          ['😢', '😔', '😐', '🙂', '😊'][i],
                          style: TextStyle(
                            fontSize: mood == s ? 32 : 24,
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: tagCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Tags (comma separated)',
                      prefixIcon: Icon(Icons.tag_rounded, size: 18),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      Navigator.pop(ctx);
                      final tags = tagCtrl.text
                          .split(',')
                          .map((t) => t.trim())
                          .where((t) => t.isNotEmpty)
                          .toList();
                      final ok = await ref
                          .read(journalNotifierProvider.notifier)
                          .createJournal(
                            content: contentCtrl.text,
                            moodScore: mood,
                            tags: tags,
                          );
                      if (!ok && mounted) {
                        context.showErrorSnackBar(
                            'Failed to save journal entry');
                      }
                    },
                    child: const Text('Save Entry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(journalNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Journal'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () {},
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _createJournal,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
      body: state.isLoading && state.journals.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(16),
              child: LoadingList(itemCount: 5),
            )
          : state.journals.isEmpty
              ? EmptyStateWidget(
                  icon: Icons.book_outlined,
                  title: 'No journal entries yet',
                  subtitle: 'Tap + to write your first entry',
                  actionLabel: 'Write Now',
                  onAction: _createJournal,
                )
              : RefreshIndicator(
                  onRefresh: () => ref
                      .read(journalNotifierProvider.notifier)
                      .loadJournals(refresh: true),
                  child: ListView.builder(
                    controller: _scrollCtrl,
                    padding: const EdgeInsets.only(top: 8, bottom: 100),
                    itemCount: state.journals.length +
                        (state.hasMore ? 1 : 0),
                    itemBuilder: (_, i) {
                      if (i == state.journals.length) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }
                      final journal = state.journals[i];
                      return JournalEntryCard(
                        journal: journal,
                        onDelete: () => ref
                            .read(journalNotifierProvider.notifier)
                            .deleteJournal(journal.id),
                      );
                    },
                  ),
                ),
    );
  }
}
