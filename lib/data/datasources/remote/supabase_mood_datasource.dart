import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/supabase_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../../models/mood_model.dart';

class SupabaseMoodDatasource {
  SupabaseMoodDatasource(this._client);

  final SupabaseClient _client;

  Future<MoodModel> saveMood({
    required String userId,
    required int moodScore,
    String? note,
  }) async {
    try {
      final data = await _client
          .from(SupabaseConstants.moodsTable)
          .insert({
            SupabaseConstants.colUserId: userId,
            SupabaseConstants.colMoodScore: moodScore,
            if (note != null) SupabaseConstants.colNote: note,
            SupabaseConstants.colRecordedAt:
                DateTime.now().toIso8601String(),
          })
          .select()
          .single();

      return MoodModel.fromJson(data);
    } catch (e) {
      throw ServerException(message: 'Save mood error: $e');
    }
  }

  Future<List<MoodModel>> getMoodHistory({
    required String userId,
    int limitDays = 30,
  }) async {
    try {
      final since = DateTime.now().subtract(Duration(days: limitDays));

      final data = await _client
          .from(SupabaseConstants.moodsTable)
          .select()
          .eq(SupabaseConstants.colUserId, userId)
          .gte(SupabaseConstants.colRecordedAt, since.toIso8601String())
          .order(SupabaseConstants.colRecordedAt, ascending: false);

      return (data as List<dynamic>)
          .map((e) => MoodModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ServerException(message: 'Get mood history error: $e');
    }
  }

  Future<MoodModel?> getTodayMood(String userId) async {
    try {
      final today = DateTime.now();
      final startOfDay =
          DateTime(today.year, today.month, today.day).toIso8601String();
      final endOfDay =
          DateTime(today.year, today.month, today.day, 23, 59, 59)
              .toIso8601String();

      final data = await _client
          .from(SupabaseConstants.moodsTable)
          .select()
          .eq(SupabaseConstants.colUserId, userId)
          .gte(SupabaseConstants.colRecordedAt, startOfDay)
          .lte(SupabaseConstants.colRecordedAt, endOfDay)
          .order(SupabaseConstants.colRecordedAt, ascending: false)
          .limit(1);

      final list = data as List<dynamic>;
      if (list.isEmpty) return null;
      return MoodModel.fromJson(list.first as Map<String, dynamic>);
    } catch (e) {
      throw ServerException(message: 'Get today mood error: $e');
    }
  }
}
