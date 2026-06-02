import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_text_styles.dart';
import '../../../core/extensions/context_extension.dart';
import '../../providers/mood_provider.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';
import '../../widgets/mood/mood_chart.dart';
import '../../widgets/mood/mood_selector.dart';

class MoodTrackerScreen extends ConsumerStatefulWidget {
  const MoodTrackerScreen({super.key});

  @override
  ConsumerState<MoodTrackerScreen> createState() => _MoodTrackerScreenState();
}

class _MoodTrackerScreenState extends ConsumerState<MoodTrackerScreen> {
  int? _selectedScore;
  final _noteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(moodNotifierProvider.notifier).loadHistory();
    });
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_selectedScore == null) {
      context.showErrorSnackBar('Please select a mood');
      return;
    }
    context.unfocus();
    final ok = await ref.read(moodNotifierProvider.notifier).saveMood(
          moodScore: _selectedScore!,
          note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
        );
    if (!mounted) return;
    if (ok) {
      context.showSuccessSnackBar('Mood logged ✓');
      setState(() {
        _selectedScore = null;
        _noteCtrl.clear();
      });
    } else {
      context.showErrorSnackBar('Failed to save mood');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(moodNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Mood Tracker')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MoodSelector(
              selectedScore: _selectedScore,
              onSelected: (s) => setState(() => _selectedScore = s),
            ),
            const SizedBox(height: 20),

            AppTextField(
              controller: _noteCtrl,
              hintText: 'Add a note (optional)…',
              maxLines: 3,
              minLines: 2,
            ),
            const SizedBox(height: 20),

            AppButton(
              label: 'Log Mood',
              onPressed: _save,
              isLoading: state.isLoading,
            ),
            const SizedBox(height: 36),

            Text('Recent History', style: AppTextStyles.headlineSmall),
            const SizedBox(height: 16),

            MoodChart(moodHistory: state.history),
          ],
        ),
      ),
    );
  }
}
