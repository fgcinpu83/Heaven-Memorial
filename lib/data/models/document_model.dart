import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/document_entity.dart';

part 'document_model.freezed.dart';
part 'document_model.g.dart';

@freezed
class DocumentModel with _$DocumentModel {
  const factory DocumentModel({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'file_name') required String fileName,
    @JsonKey(name: 'file_path') required String filePath,
    String? category,
    @JsonKey(name: 'file_size') int? fileSize,
    @JsonKey(name: 'mime_type') String? mimeType,
    @JsonKey(name: 'is_encrypted') @Default(true) bool isEncrypted,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _DocumentModel;

  factory DocumentModel.fromJson(Map<String, dynamic> json) =>
      _$DocumentModelFromJson(json);
}

extension DocumentModelX on DocumentModel {
  DocumentEntity toEntity() => DocumentEntity(
        id: id,
        userId: userId,
        fileName: fileName,
        filePath: filePath,
        category: category,
        fileSize: fileSize,
        mimeType: mimeType,
        isEncrypted: isEncrypted,
        createdAt: createdAt,
      );
}
