import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/mood_entity.dart';

part 'mood_model.freezed.dart';
part 'mood_model.g.dart';

@freezed
class MoodModel with _$MoodModel {
  const factory MoodModel({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'mood_score') required int moodScore,
    String? note,
    @JsonKey(name: 'recorded_at') required DateTime recordedAt,
  }) = _MoodModel;

  factory MoodModel.fromJson(Map<String, dynamic> json) =>
      _$MoodModelFromJson(json);
}

extension MoodModelX on MoodModel {
  MoodEntity toEntity() => MoodEntity(
        id: id,
        userId: userId,
        moodScore: moodScore,
        note: note,
        recordedAt: recordedAt,
      );
}
