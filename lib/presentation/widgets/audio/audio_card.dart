import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../domain/entities/audio_entity.dart';

class AudioCard extends StatelessWidget {
  const AudioCard({
    super.key,
    required this.audio,
    required this.isPlaying,
    required this.onTap,
    this.isPremiumUser = false,
  });

  final AudioEntity audio;
  final bool isPlaying;
  final VoidCallback onTap;
  final bool isPremiumUser;

  @override
  Widget build(BuildContext context) {
    final locked = audio.isPremium && !isPremiumUser;

    return GestureDetector(
      onTap: locked ? null : onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isPlaying
              ? AppColors.primary.withOpacity(0.08)
              : Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isPlaying ? AppColors.primary : AppColors.divider,
            width: isPlaying ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            // Cover
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: audio.coverUrl != null
                  ? CachedNetworkImage(
                      imageUrl: audio.coverUrl!,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      placeholder: (_, __) =>
                          const _CoverPlaceholder(size: 56),
                      errorWidget: (_, __, ___) =>
                          const _CoverPlaceholder(size: 56),
                    )
                  : const _CoverPlaceholder(size: 56),
            ),
            const SizedBox(width: 12),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    audio.title,
                    style: AppTextStyles.labelLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (audio.description != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      audio.description!,
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        audio.durationFormatted,
                        style: AppTextStyles.labelSmall,
                      ),
                      if (audio.isPremium) ...[
                        const SizedBox(width: 6),
                        const _PremiumBadge(),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // Play indicator or lock
            const SizedBox(width: 8),
            locked
                ? const Icon(Icons.lock_outline_rounded,
                    size: 20, color: AppColors.textHint)
                : AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: isPlaying
                        ? const Icon(Icons.pause_circle_outline_rounded,
                            key: ValueKey('pause'),
                            size: 36,
                            color: AppColors.primary)
                        : const Icon(Icons.play_circle_outline_rounded,
                            key: ValueKey('play'),
                            size: 36,
                            color: AppColors.textSecondary),
                  ),
          ],
        ),
      ),
    );
  }
}

class _CoverPlaceholder extends StatelessWidget {
  const _CoverPlaceholder({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        color: AppColors.primary.withOpacity(0.12),
        child: const Icon(
          Icons.music_note_rounded,
          color: AppColors.primary,
          size: 24,
        ),
      );
}

class _PremiumBadge extends StatelessWidget {
  const _PremiumBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Text(
        'PRO',
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
