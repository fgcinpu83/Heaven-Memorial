import 'dart:typed_data';

import 'package:dartz/dartz.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../../core/utils/encryption_utils.dart';
import '../../domain/entities/document_entity.dart';
import '../../domain/repositories/document_repository.dart';
import '../datasources/local/secure_storage_datasource.dart';
import '../datasources/remote/supabase_document_datasource.dart';

class DocumentRepositoryImpl implements DocumentRepository {
  DocumentRepositoryImpl(this._remote, this._secureStorage, this._network);

  final SupabaseDocumentDatasource _remote;
  final SecureStorageDatasource _secureStorage;
  final NetworkInfo _network;

  Future<String> _getOrCreateEncryptionKey() async {
    var key = await _secureStorage.getEncryptionKey();
    if (key == null) {
      key = EncryptionUtils.generateKey();
      await _secureStorage.saveEncryptionKey(key);
    }
    return key;
  }

  @override
  Future<Either<Failure, DocumentEntity>> uploadDocument({
    required String userId,
    required String fileName,
    required Uint8List fileBytes,
    required String mimeType,
    String? category,
  }) async {
    if (!await _network.isConnected) return const Left(NetworkFailure());
    try {
      final key = await _getOrCreateEncryptionKey();
      final encryptedBytes =
          await EncryptionUtils.encryptBytesIsolate(fileBytes, key);
      final encryptedByteArray =
          Uint8List.fromList(encryptedBytes.codeUnits);

      final model = await _remote.uploadDocument(
        userId: userId,
        fileName: fileName,
        encryptedBytes: encryptedByteArray,
        mimeType: mimeType,
        category: category,
      );
      return Right(model.toEntity());
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } on EncryptionException catch (e) {
      return Left(EncryptionFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<DocumentEntity>>> getDocuments(
      String userId) async {
    if (!await _network.isConnected) return const Left(NetworkFailure());
    try {
      final models = await _remote.getDocuments(userId);
      return Right(models.map((m) => m.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, Uint8List>> downloadDocument(
      DocumentEntity document) async {
    if (!await _network.isConnected) return const Left(NetworkFailure());
    try {
      final encryptedBytes =
          await _remote.downloadDocument(document.filePath);
      if (!document.isEncrypted) return Right(encryptedBytes);

      final key = await _secureStorage.getEncryptionKey();
      if (key == null) {
        return const Left(
            EncryptionFailure(message: 'Encryption key not found.'));
      }
      final payload = String.fromCharCodes(encryptedBytes);
      final decryptedBytes = EncryptionUtils.decryptBytes(payload, key);
      return Right(decryptedBytes);
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } on EncryptionException catch (e) {
      return Left(EncryptionFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteDocument(
      DocumentEntity document) async {
    if (!await _network.isConnected) return const Left(NetworkFailure());
    try {
      await _remote.deleteDocument(
          documentId: document.id, filePath: document.filePath);
      return const Right(null);
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    }
  }
}
