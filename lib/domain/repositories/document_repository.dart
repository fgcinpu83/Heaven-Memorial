import 'dart:typed_data';

import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/document_entity.dart';

abstract class DocumentRepository {
  /// Encrypts and uploads a document.
  Future<Either<Failure, DocumentEntity>> uploadDocument({
    required String userId,
    required String fileName,
    required Uint8List fileBytes,
    required String mimeType,
    String? category,
  });

  /// Returns all documents for [userId].
  Future<Either<Failure, List<DocumentEntity>>> getDocuments(String userId);

  /// Downloads and decrypts a document.
  Future<Either<Failure, Uint8List>> downloadDocument(
      DocumentEntity document);

  /// Deletes a document and its file from storage.
  Future<Either<Failure, void>> deleteDocument(DocumentEntity document);
}
