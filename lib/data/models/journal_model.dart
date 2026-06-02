import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/journal_entity.dart';

part 'journal_model.freezed.dart';
part 'journal_model.g.dart';

@freezed
class JournalModel with _$JournalModel {
  const factory JournalModel({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    required String content,
    @JsonKey(name: 'mood_score') int? moodScore,
    @Default([]) List<String> tags,
    @JsonKey(name: 'image_urls') @Default([]) List<String> imageUrls,
    @JsonKey(name: 'audio_url') String? audioUrl,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _JournalModel;

  factory JournalModel.fromJson(Map<String, dynamic> json) =>
      _$JournalModelFromJson(json);
}

extension JournalModelX on JournalModel {
  JournalEntity toEntity() => JournalEntity(
        id: id,
        userId: userId,
        content: content,
        moodScore: moodScore,
        tags: tags,
        imageUrls: imageUrls,
        audioUrl: audioUrl,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
}
