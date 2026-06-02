import 'package:equatable/equatable.dart';

class DocumentEntity extends Equatable {
  const DocumentEntity({
    required this.id,
    required this.userId,
    required this.fileName,
    required this.filePath,
    this.category,
    this.fileSize,
    this.mimeType,
    this.isEncrypted = true,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String fileName;

  /// Relative path within the Supabase storage bucket.
  final String filePath;
  final String? category;
  final int? fileSize;
  final String? mimeType;
  final bool isEncrypted;
  final DateTime createdAt;

  String get fileSizeFormatted {
    if (fileSize == null) return 'Unknown size';
    final kb = fileSize! / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
    return '${(kb / 1024).toStringAsFixed(1)} MB';
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        fileName,
        filePath,
        category,
        fileSize,
        mimeType,
        isEncrypted,
        createdAt,
      ];
}
