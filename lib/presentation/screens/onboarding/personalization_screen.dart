import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/app_button.dart';

class PersonalizationScreen extends ConsumerStatefulWidget {
  const PersonalizationScreen({super.key});

  @override
  ConsumerState<PersonalizationScreen> createState() =>
      _PersonalizationScreenState();
}

class _PersonalizationScreenState
    extends ConsumerState<PersonalizationScreen> {
  String? _selectedLossType;
  int _daysSinceLoss = 0;

  Future<void> _save() async {
    final user = await ref.read(currentUserProvider.future);
    if (user == null) {
      context.go('/login');
      return;
    }
    final notifier = ref.read(authNotifierProvider.notifier);
    await notifier.updateProfile(
      lossType: _selectedLossType,
      daysSinceLoss: _daysSinceLoss,
      onboardingCompleted: true,
    );
    if (!mounted) return;
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final isLoading =
        ref.watch(authNotifierProvider.select((s) => s.isLoading));

    return Scaffold(
      appBar: AppBar(
        title: const Text('About You'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Who did you lose?', style: AppTextStyles.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'This helps us personalise your experience.',
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),

            // Loss types
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: AppConstants.lossTypes.map((type) {
                final selected = _selectedLossType == type;
                return ChoiceChip(
                  label: Text(type),
                  selected: selected,
                  onSelected: (_) =>
                      setState(() => _selectedLossType = type),
                  selectedColor: AppColors.primary.withOpacity(0.2),
                  backgroundColor: AppColors.cardBackground,
                  labelStyle: AppTextStyles.labelMedium.copyWith(
                    color: selected ? AppColors.primary : AppColors.textPrimary,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(
                      color:
                          selected ? AppColors.primary : AppColors.divider,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 36),

            Text('How long ago?', style: AppTextStyles.headlineMedium),
            const SizedBox(height: 16),

            _DaySlider(
              value: _daysSinceLoss,
              onChanged: (v) => setState(() => _daysSinceLoss = v),
            ),
            const SizedBox(height: 48),

            AppButton(
              label: 'Continue',
              onPressed: _save,
              isLoading: isLoading,
            ),
            const SizedBox(height: 16),
            Center(
              child: TextButton(
                onPressed: () => context.go('/home'),
                child: const Text("I'll fill this in later"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DaySlider extends StatelessWidget {
  const _DaySlider({required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  String get _label {
    if (value == 0) return 'Less than a week';
    if (value < 30) return '$value days ago';
    if (value < 365) return '${(value / 30).round()} months ago';
    return '${(value / 365).round()} year(s) ago';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(_label, style: AppTextStyles.bodyLarge),
        Slider(
          value: value.toDouble(),
          min: 0,
          max: 3650,
          divisions: 100,
          activeColor: AppColors.primary,
          onChanged: (v) => onChanged(v.toInt()),
        ),
      ],
    );
  }
}
