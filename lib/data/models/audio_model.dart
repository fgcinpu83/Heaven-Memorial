import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/audio_entity.dart';

part 'audio_model.freezed.dart';
part 'audio_model.g.dart';

@freezed
class AudioModel with _$AudioModel {
  const factory AudioModel({
    required String id,
    required String title,
    String? description,
    @JsonKey(name: 'duration_seconds') int? durationSeconds,
    @JsonKey(name: 'audio_url') required String audioUrl,
    @JsonKey(name: 'cover_url') String? coverUrl,
    String? category,
    @JsonKey(name: 'is_premium') @Default(false) bool isPremium,
    @JsonKey(name: 'order_index') int? orderIndex,
  }) = _AudioModel;

  factory AudioModel.fromJson(Map<String, dynamic> json) =>
      _$AudioModelFromJson(json);
}

extension AudioModelX on AudioModel {
  AudioEntity toEntity() => AudioEntity(
        id: id,
        title: title,
        description: description,
        durationSeconds: durationSeconds,
        audioUrl: audioUrl,
        coverUrl: coverUrl,
        category: category,
        isPremium: isPremium,
        orderIndex: orderIndex,
      );
}
