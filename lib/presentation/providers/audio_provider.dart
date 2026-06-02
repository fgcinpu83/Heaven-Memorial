import 'package:audio_service/audio_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../domain/entities/audio_entity.dart';
import '../../injection/injection_container.dart';
import '../../domain/repositories/audio_repository.dart';

// ── Audio Player State ───────────────────────────────────────

class AudioPlayerState {
  const AudioPlayerState({
    this.tracks = const [],
    this.currentTrack,
    this.isPlaying = false,
    this.isLoading = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.error,
  });

  final List<AudioEntity> tracks;
  final AudioEntity? currentTrack;
  final bool isPlaying;
  final bool isLoading;
  final Duration position;
  final Duration duration;
  final String? error;

  AudioPlayerState copyWith({
    List<AudioEntity>? tracks,
    AudioEntity? currentTrack,
    bool? isPlaying,
    bool? isLoading,
    Duration? position,
    Duration? duration,
    String? error,
  }) {
    return AudioPlayerState(
      tracks: tracks ?? this.tracks,
      currentTrack: currentTrack ?? this.currentTrack,
      isPlaying: isPlaying ?? this.isPlaying,
      isLoading: isLoading ?? this.isLoading,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      error: error,
    );
  }

  double get progressFraction {
    if (duration.inMilliseconds == 0) return 0.0;
    return position.inMilliseconds / duration.inMilliseconds;
  }
}

// ── Notifier ─────────────────────────────────────────────────

class AudioNotifier extends StateNotifier<AudioPlayerState> {
  AudioNotifier() : super(const AudioPlayerState()) {
    _player = AudioPlayer();
    _listenToPlayer();
  }

  late final AudioPlayer _player;

  void _listenToPlayer() {
    _player.playerStateStream.listen((playerState) {
      state = state.copyWith(
        isPlaying: playerState.playing,
        isLoading:
            playerState.processingState == ProcessingState.loading ||
                playerState.processingState == ProcessingState.buffering,
      );
    });

    _player.positionStream.listen((pos) {
      state = state.copyWith(position: pos);
    });

    _player.durationStream.listen((dur) {
      if (dur != null) state = state.copyWith(duration: dur);
    });
  }

  Future<void> loadTracks({bool isPremium = false}) async {
    state = state.copyWith(isLoading: true);
    final result =
        await sl<AudioRepository>().getAudios(includePremium: isPremium);
    result.fold(
      (f) => state = state.copyWith(isLoading: false, error: f.message),
      (tracks) => state = state.copyWith(tracks: tracks, isLoading: false),
    );
  }

  Future<void> play(AudioEntity track) async {
    try {
      state = state.copyWith(currentTrack: track, isLoading: true);
      await _player.setUrl(track.audioUrl);
      await _player.play();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Could not play audio: $e',
      );
    }
  }

  Future<void> pause() => _player.pause();
  Future<void> resume() => _player.play();

  Future<void> seekTo(Duration position) => _player.seek(position);

  Future<void> playNext() async {
    final tracks = state.tracks;
    final current = state.currentTrack;
    if (current == null || tracks.isEmpty) return;

    final idx = tracks.indexWhere((t) => t.id == current.id);
    if (idx < tracks.length - 1) {
      await play(tracks[idx + 1]);
    }
  }

  Future<void> playPrev() async {
    final tracks = state.tracks;
    final current = state.currentTrack;
    if (current == null || tracks.isEmpty) return;

    final idx = tracks.indexWhere((t) => t.id == current.id);
    if (idx > 0) {
      await play(tracks[idx - 1]);
    }
  }

  void clearError() => state = state.copyWith(error: null);

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}

final audioNotifierProvider =
    StateNotifierProvider<AudioNotifier, AudioPlayerState>(
        (ref) => AudioNotifier());
