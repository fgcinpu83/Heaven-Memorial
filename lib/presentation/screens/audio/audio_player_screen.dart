import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../providers/audio_provider.dart';
import '../../providers/subscription_provider.dart';
import '../../widgets/audio/audio_card.dart';
import '../../widgets/audio/mini_player.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/loading_overlay.dart';

class AudioPlayerScreen extends ConsumerStatefulWidget {
  const AudioPlayerScreen({super.key});

  @override
  ConsumerState<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends ConsumerState<AudioPlayerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final isPremium = ref.read(isPremiumProvider);
      ref.read(audioNotifierProvider.notifier).loadTracks(isPremium: isPremium);
    });
  }

  @override
  Widget build(BuildContext context) {
    final audioState = ref.watch(audioNotifierProvider);
    final notifier = ref.read(audioNotifierProvider.notifier);
    final isPremium = ref.watch(isPremiumProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Healing Audio')),
      body: Column(
        children: [
          // Track list
          Expanded(
            child: audioState.isLoading
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: LoadingList(itemCount: 6),
                  )
                : audioState.tracks.isEmpty
                    ? audioState.error != null
                        ? AppErrorWidget(
                            message: audioState.error!,
                            onRetry: () => notifier.loadTracks(
                                isPremium: isPremium),
                          )
                        : const EmptyStateWidget(
                            icon: Icons.headphones_outlined,
                            title: 'No audio available',
                            subtitle:
                                'Check back soon for healing meditations',
                          )
                    : ListView.builder(
                        padding: const EdgeInsets.only(
                            top: 8, bottom: 16),
                        itemCount: audioState.tracks.length,
                        itemBuilder: (_, i) {
                          final track = audioState.tracks[i];
                          final playing =
                              audioState.currentTrack?.id == track.id &&
                                  audioState.isPlaying;
                          return AudioCard(
                            audio: track,
                            isPlaying: playing,
                            isPremiumUser: isPremium,
                            onTap: () => notifier.play(track),
                          );
                        },
                      ),
          ),

          // Mini player
          const MiniPlayer(),
        ],
      ),
    );
  }
}
