import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/supabase_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../../models/journal_model.dart';

class SupabaseJournalDatasource {
  SupabaseJournalDatasource(this._client);

  final SupabaseClient _client;

  Future<JournalModel> createJournal({
    required String userId,
    required String content,
    int? moodScore,
    List<String>? tags,
    List<String>? imageUrls,
    String? audioUrl,
  }) async {
    try {
      final data = await _client
          .from(SupabaseConstants.journalsTable)
          .insert({
            SupabaseConstants.colUserId: userId,
            SupabaseConstants.colContent: content,
            if (moodScore != null) SupabaseConstants.colMoodScore: moodScore,
            if (tags != null) SupabaseConstants.colTags: tags,
            if (imageUrls != null) SupabaseConstants.colImageUrls: imageUrls,
            if (audioUrl != null) SupabaseConstants.colAudioUrl: audioUrl,
          })
          .select()
          .single();

      return JournalModel.fromJson(data);
    } catch (e) {
      throw ServerException(message: 'Create journal error: $e');
    }
  }

  Future<List<JournalModel>> getJournals({
    required String userId,
    int page = 0,
    int pageSize = AppConstants.journalPageSize,
  }) async {
    try {
      final from = page * pageSize;
      final to = from + pageSize - 1;

      final data = await _client
          .from(SupabaseConstants.journalsTable)
          .select()
          .eq(SupabaseConstants.colUserId, userId)
          .order(SupabaseConstants.colCreatedAt, ascending: false)
          .range(from, to);

      return (data as List<dynamic>)
          .map((e) => JournalModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ServerException(message: 'Get journals error: $e');
    }
  }

  Future<JournalModel> getJournalById(String id) async {
    try {
      final data = await _client
          .from(SupabaseConstants.journalsTable)
          .select()
          .eq(SupabaseConstants.colId, id)
          .single();

      return JournalModel.fromJson(data);
    } catch (e) {
      throw ServerException(message: 'Get journal error: $e');
    }
  }

  Future<JournalModel> updateJournal({
    required String id,
    String? content,
    int? moodScore,
    List<String>? tags,
    List<String>? imageUrls,
    String? audioUrl,
  }) async {
    try {
      final updates = <String, dynamic>{
        SupabaseConstants.colUpdatedAt: DateTime.now().toIso8601String(),
        if (content != null) SupabaseConstants.colContent: content,
        if (moodScore != null) SupabaseConstants.colMoodScore: moodScore,
        if (tags != null) SupabaseConstants.colTags: tags,
        if (imageUrls != null) SupabaseConstants.colImageUrls: imageUrls,
        if (audioUrl != null) SupabaseConstants.colAudioUrl: audioUrl,
      };

      final data = await _client
          .from(SupabaseConstants.journalsTable)
          .update(updates)
          .eq(SupabaseConstants.colId, id)
          .select()
          .single();

      return JournalModel.fromJson(data);
    } catch (e) {
      throw ServerException(message: 'Update journal error: $e');
    }
  }

  Future<void> deleteJournal(String id) async {
    try {
      await _client
          .from(SupabaseConstants.journalsTable)
          .delete()
          .eq(SupabaseConstants.colId, id);
    } catch (e) {
      throw ServerException(message: 'Delete journal error: $e');
    }
  }
}
