import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../providers/audio_provider.dart';

class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(audioNotifierProvider);

    if (state.currentTrack == null) return const SizedBox.shrink();

    final notifier = ref.read(audioNotifierProvider.notifier);
    final track = state.currentTrack!;

    return Material(
      elevation: 8,
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          border:
              const Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: Column(
          children: [
            // Progress bar
            SizedBox(
              height: 2,
              child: LinearProgressIndicator(
                value: state.progressFraction,
                backgroundColor: AppColors.divider,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                // Track info
                Expanded(
                  child: Text(
                    track.title,
                    style: AppTextStyles.labelMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),

                // Prev
                IconButton(
                  onPressed: notifier.playPrev,
                  icon: const Icon(Icons.skip_previous_rounded),
                  iconSize: 22,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  color: AppColors.textSecondary,
                ),

                // Play / pause
                IconButton(
                  onPressed: state.isPlaying
                      ? notifier.pause
                      : notifier.resume,
                  icon: state.isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        )
                      : Icon(
                          state.isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                        ),
                  iconSize: 28,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                  color: AppColors.primary,
                ),

                // Next
                IconButton(
                  onPressed: notifier.playNext,
                  icon: const Icon(Icons.skip_next_rounded),
                  iconSize: 22,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
