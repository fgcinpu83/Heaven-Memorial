import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/supabase_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../../models/document_model.dart';

class SupabaseDocumentDatasource {
  SupabaseDocumentDatasource(this._client);

  final SupabaseClient _client;
  final _uuid = const Uuid();

  Future<DocumentModel> uploadDocument({
    required String userId,
    required String fileName,
    required Uint8List encryptedBytes,
    required String mimeType,
    String? category,
  }) async {
    try {
      final fileId = _uuid.v4();
      final storagePath = '$userId/$fileId/${fileName}';

      // Upload to Supabase Storage (already encrypted)
      await _client.storage
          .from(AppConstants.documentsBucket)
          .uploadBinary(
            storagePath,
            encryptedBytes,
            fileOptions: FileOptions(
              contentType: 'application/octet-stream', // encrypted = opaque
              upsert: false,
            ),
          );

      // Store metadata
      final data = await _client
          .from(SupabaseConstants.documentsTable)
          .insert({
            SupabaseConstants.colUserId: userId,
            SupabaseConstants.colFileName: fileName,
            SupabaseConstants.colFilePath: storagePath,
            if (category != null) SupabaseConstants.colCategory: category,
            SupabaseConstants.colFileSize: encryptedBytes.length,
            SupabaseConstants.colMimeType: mimeType,
            SupabaseConstants.colIsEncrypted: true,
          })
          .select()
          .single();

      return DocumentModel.fromJson(data);
    } catch (e) {
      throw StorageException(message: 'Document upload error: $e');
    }
  }

  Future<List<DocumentModel>> getDocuments(String userId) async {
    try {
      final data = await _client
          .from(SupabaseConstants.documentsTable)
          .select()
          .eq(SupabaseConstants.colUserId, userId)
          .order(SupabaseConstants.colCreatedAt, ascending: false);

      return (data as List<dynamic>)
          .map((e) => DocumentModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ServerException(message: 'Get documents error: $e');
    }
  }

  Future<Uint8List> downloadDocument(String filePath) async {
    try {
      final bytes = await _client.storage
          .from(AppConstants.documentsBucket)
          .download(filePath);
      return bytes;
    } catch (e) {
      throw StorageException(message: 'Document download error: $e');
    }
  }

  Future<void> deleteDocument({
    required String documentId,
    required String filePath,
  }) async {
    try {
      // Delete file from storage
      await _client.storage
          .from(AppConstants.documentsBucket)
          .remove([filePath]);

      // Delete metadata
      await _client
          .from(SupabaseConstants.documentsTable)
          .delete()
          .eq(SupabaseConstants.colId, documentId);
    } catch (e) {
      throw StorageException(message: 'Document delete error: $e');
    }
  }
}
