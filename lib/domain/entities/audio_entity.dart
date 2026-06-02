import 'package:equatable/equatable.dart';

class AudioEntity extends Equatable {
  const AudioEntity({
    required this.id,
    required this.title,
    this.description,
    this.durationSeconds,
    required this.audioUrl,
    this.coverUrl,
    this.category,
    this.isPremium = false,
    this.orderIndex,
  });

  final String id;
  final String title;
  final String? description;
  final int? durationSeconds;
  final String audioUrl;
  final String? coverUrl;
  final String? category;
  final bool isPremium;
  final int? orderIndex;

  String get durationFormatted {
    if (durationSeconds == null) return '--:--';
    final minutes = durationSeconds! ~/ 60;
    final seconds = durationSeconds! % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        durationSeconds,
        audioUrl,
        coverUrl,
        category,
        isPremium,
        orderIndex,
      ];
}
