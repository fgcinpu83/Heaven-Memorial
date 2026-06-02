import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/journal_entity.dart';
import '../../domain/usecases/journal/create_journal_usecase.dart';
import '../../domain/usecases/journal/delete_journal_usecase.dart';
import '../../domain/usecases/journal/get_journals_usecase.dart';
import '../../injection/injection_container.dart';

// ── State ────────────────────────────────────────────────────

class JournalState {
  const JournalState({
    this.journals = const [],
    this.isLoading = false,
    this.error,
    this.hasMore = true,
    this.currentPage = 0,
  });

  final List<JournalEntity> journals;
  final bool isLoading;
  final String? error;
  final bool hasMore;
  final int currentPage;

  JournalState copyWith({
    List<JournalEntity>? journals,
    bool? isLoading,
    String? error,
    bool? hasMore,
    int? currentPage,
  }) {
    return JournalState(
      journals: journals ?? this.journals,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
    );
  }
}

// ── Notifier ─────────────────────────────────────────────────

class JournalNotifier extends StateNotifier<JournalState> {
  JournalNotifier() : super(const JournalState());

  String? get _userId =>
      Supabase.instance.client.auth.currentUser?.id;

  Future<void> loadJournals({bool refresh = false}) async {
    final userId = _userId;
    if (userId == null) return;

    if (refresh) {
      state = const JournalState(isLoading: true);
    } else {
      if (state.isLoading || !state.hasMore) return;
      state = state.copyWith(isLoading: true);
    }

    final result = await sl<GetJournalsUseCase>().call(
      GetJournalsParams(
        userId: userId,
        page: refresh ? 0 : state.currentPage,
      ),
    );

    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        error: failure.message,
      ),
      (newJournals) {
        final existing = refresh ? <JournalEntity>[] : state.journals;
        state = state.copyWith(
          journals: [...existing, ...newJournals],
          isLoading: false,
          hasMore: newJournals.length == 15,
          currentPage: refresh ? 1 : state.currentPage + 1,
        );
      },
    );
  }

  Future<bool> createJournal({
    required String content,
    int? moodScore,
    List<String>? tags,
    List<String>? imageUrls,
    String? audioUrl,
  }) async {
    final userId = _userId;
    if (userId == null) return false;

    state = state.copyWith(isLoading: true);
    final result = await sl<CreateJournalUseCase>().call(
      CreateJournalParams(
        userId: userId,
        content: content,
        moodScore: moodScore,
        tags: tags,
        imageUrls: imageUrls,
        audioUrl: audioUrl,
      ),
    );

    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return false;
      },
      (journal) {
        // Prepend to list (optimistic)
        state = state.copyWith(
          journals: [journal, ...state.journals],
          isLoading: false,
        );
        return true;
      },
    );
  }

  Future<bool> deleteJournal(String id) async {
    final result = await sl<DeleteJournalUseCase>().call(id);
    return result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
        return false;
      },
      (_) {
        state = state.copyWith(
          journals: state.journals.where((j) => j.id != id).toList(),
        );
        return true;
      },
    );
  }

  void clearError() => state = state.copyWith(error: null);
}

final journalNotifierProvider =
    StateNotifierProvider<JournalNotifier, JournalState>(
        (_) => JournalNotifier());
