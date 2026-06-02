import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/mood_entity.dart';
import '../../domain/usecases/mood/get_mood_history_usecase.dart';
import '../../domain/usecases/mood/save_mood_usecase.dart';
import '../../injection/injection_container.dart';

class MoodState {
  const MoodState({
    this.history = const [],
    this.todayMood,
    this.isLoading = false,
    this.error,
  });

  final List<MoodEntity> history;
  final MoodEntity? todayMood;
  final bool isLoading;
  final String? error;

  MoodState copyWith({
    List<MoodEntity>? history,
    MoodEntity? todayMood,
    bool? isLoading,
    String? error,
  }) {
    return MoodState(
      history: history ?? this.history,
      todayMood: todayMood ?? this.todayMood,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class MoodNotifier extends StateNotifier<MoodState> {
  MoodNotifier() : super(const MoodState());

  String? get _userId => Supabase.instance.client.auth.currentUser?.id;

  Future<void> loadHistory({int limitDays = 30}) async {
    final userId = _userId;
    if (userId == null) return;

    state = state.copyWith(isLoading: true);
    final result = await sl<GetMoodHistoryUseCase>().call(
      GetMoodHistoryParams(userId: userId, limitDays: limitDays),
    );

    result.fold(
      (f) => state = state.copyWith(isLoading: false, error: f.message),
      (history) {
        final today = history.isNotEmpty &&
                DateTime.now()
                        .difference(history.first.recordedAt)
                        .inHours <
                    24
            ? history.first
            : null;
        state = state.copyWith(
          history: history,
          todayMood: today,
          isLoading: false,
        );
      },
    );
  }

  Future<bool> saveMood({required int score, String? note}) async {
    final userId = _userId;
    if (userId == null) return false;

    state = state.copyWith(isLoading: true);
    final result = await sl<SaveMoodUseCase>().call(
      SaveMoodParams(userId: userId, moodScore: score, note: note),
    );

    return result.fold(
      (f) {
        state = state.copyWith(isLoading: false, error: f.message);
        return false;
      },
      (mood) {
        state = state.copyWith(
          history: [mood, ...state.history],
          todayMood: mood,
          isLoading: false,
        );
        return true;
      },
    );
  }

  void clearError() => state = state.copyWith(error: null);
}

final moodNotifierProvider =
    StateNotifierProvider<MoodNotifier, MoodState>((ref) => MoodNotifier());

/// Convenience: just today's mood score (nullable)
final todayMoodProvider = Provider<int?>((ref) {
  return ref.watch(moodNotifierProvider).todayMood?.moodScore;
});
