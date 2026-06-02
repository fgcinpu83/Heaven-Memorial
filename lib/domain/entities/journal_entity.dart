import 'package:equatable/equatable.dart';

class JournalEntity extends Equatable {
  const JournalEntity({
    required this.id,
    required this.userId,
    required this.content,
    this.moodScore,
    this.tags = const [],
    this.imageUrls = const [],
    this.audioUrl,
    required this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String userId;
  final String content;
  final int? moodScore;
  final List<String> tags;
  final List<String> imageUrls;
  final String? audioUrl;
  final DateTime createdAt;
  final DateTime? updatedAt;

  JournalEntity copyWith({
    String? id,
    String? userId,
    String? content,
    int? moodScore,
    List<String>? tags,
    List<String>? imageUrls,
    String? audioUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return JournalEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      content: content ?? this.content,
      moodScore: moodScore ?? this.moodScore,
      tags: tags ?? this.tags,
      imageUrls: imageUrls ?? this.imageUrls,
      audioUrl: audioUrl ?? this.audioUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        content,
        moodScore,
        tags,
        imageUrls,
        audioUrl,
        createdAt,
        updatedAt,
      ];
}
