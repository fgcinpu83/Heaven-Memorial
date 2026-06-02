import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/supabase_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../../models/audio_model.dart';

class SupabaseAudioDatasource {
  SupabaseAudioDatasource(this._client);

  final SupabaseClient _client;

  Future<List<AudioModel>> getAudios({bool includePremium = false}) async {
    try {
      var query = _client
          .from(SupabaseConstants.audiosTable)
          .select()
          .order(SupabaseConstants.colOrderIndex, ascending: true);

      if (!includePremium) {
        query = query.eq('is_premium', false) as dynamic;
      }

      final data = await query;
      return (data as List<dynamic>)
          .map((e) => AudioModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ServerException(message: 'Get audios error: $e');
    }
  }

  Future<List<AudioModel>> getAudiosByCategory(String category) async {
    try {
      final data = await _client
          .from(SupabaseConstants.audiosTable)
          .select()
          .eq(SupabaseConstants.colCategory, category)
          .order(SupabaseConstants.colOrderIndex, ascending: true);

      return (data as List<dynamic>)
          .map((e) => AudioModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ServerException(message: 'Get audios by category error: $e');
    }
  }

  Future<AudioModel> getAudioById(String id) async {
    try {
      final data = await _client
          .from(SupabaseConstants.audiosTable)
          .select()
          .eq(SupabaseConstants.colId, id)
          .single();

      return AudioModel.fromJson(data);
    } catch (e) {
      throw ServerException(message: 'Get audio error: $e');
    }
  }
}
