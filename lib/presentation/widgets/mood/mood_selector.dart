import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';

class MoodSelector extends StatelessWidget {
  const MoodSelector({
    super.key,
    required this.selectedScore,
    required this.onSelected,
  });

  final int? selectedScore;
  final ValueChanged<int> onSelected;

  static const _emojis = ['😢', '😔', '😐', '🙂', '😊'];
  static const _labels = ['Very Bad', 'Bad', 'Neutral', 'Good', 'Very Good'];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('How are you feeling today?', style: AppTextStyles.headlineSmall),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(5, (i) {
            final score = i + 1;
            final isSelected = selectedScore == score;
            return GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                onSelected(score);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.moodColor(score).withOpacity(0.25)
                      : AppColors.cardBackground,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? AppColors.moodColor(score)
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(
                    _emojis[i],
                    style: TextStyle(
                      fontSize: isSelected ? 28 : 22,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        if (selectedScore != null) ...[
          const SizedBox(height: 12),
          Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Text(
                _labels[selectedScore! - 1],
                key: ValueKey(selectedScore),
                style: AppTextStyles.labelLarge.copyWith(
                  color: AppColors.moodColor(selectedScore!),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
