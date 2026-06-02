import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../core/errors/failures.dart';
import '../../entities/document_entity.dart';
import '../../repositories/document_repository.dart';

class UploadDocumentUseCase {
  const UploadDocumentUseCase(this._repository);
  final DocumentRepository _repository;

  Future<Either<Failure, DocumentEntity>> call(UploadDocumentParams params) {
    return _repository.uploadDocument(
      userId: params.userId,
      fileName: params.fileName,
      fileBytes: params.fileBytes,
      mimeType: params.mimeType,
      category: params.category,
    );
  }
}

class UploadDocumentParams extends Equatable {
  const UploadDocumentParams({
    required this.userId,
    required this.fileName,
    required this.fileBytes,
    required this.mimeType,
    this.category,
  });

  final String userId;
  final String fileName;
  final Uint8List fileBytes;
  final String mimeType;
  final String? category;

  @override
  List<Object?> get props =>
      [userId, fileName, fileBytes, mimeType, category];
}
