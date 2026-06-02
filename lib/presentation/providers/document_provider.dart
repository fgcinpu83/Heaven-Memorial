import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/document_entity.dart';
import '../../domain/usecases/document/get_documents_usecase.dart';
import '../../domain/usecases/document/upload_document_usecase.dart';
import '../../injection/injection_container.dart';

class DocumentState {
  const DocumentState({
    this.documents = const [],
    this.isLoading = false,
    this.isUploading = false,
    this.error,
  });

  final List<DocumentEntity> documents;
  final bool isLoading;
  final bool isUploading;
  final String? error;

  DocumentState copyWith({
    List<DocumentEntity>? documents,
    bool? isLoading,
    bool? isUploading,
    String? error,
  }) {
    return DocumentState(
      documents: documents ?? this.documents,
      isLoading: isLoading ?? this.isLoading,
      isUploading: isUploading ?? this.isUploading,
      error: error,
    );
  }
}

class DocumentNotifier extends StateNotifier<DocumentState> {
  DocumentNotifier() : super(const DocumentState());

  String? get _userId => Supabase.instance.client.auth.currentUser?.id;

  Future<void> loadDocuments() async {
    final userId = _userId;
    if (userId == null) return;

    state = state.copyWith(isLoading: true);
    final result = await sl<GetDocumentsUseCase>().call(userId);

    result.fold(
      (f) => state = state.copyWith(isLoading: false, error: f.message),
      (docs) => state = state.copyWith(documents: docs, isLoading: false),
    );
  }

  Future<bool> uploadDocument(UploadDocumentParams params) async {
    state = state.copyWith(isUploading: true);
    final result = await sl<UploadDocumentUseCase>().call(params);

    return result.fold(
      (f) {
        state = state.copyWith(isUploading: false, error: f.message);
        return false;
      },
      (doc) {
        state = state.copyWith(
          documents: [doc, ...state.documents],
          isUploading: false,
        );
        return true;
      },
    );
  }

  void removeDocument(String docId) {
    state = state.copyWith(
      documents: state.documents.where((d) => d.id != docId).toList(),
    );
  }

  void clearError() => state = state.copyWith(error: null);
}

final documentNotifierProvider =
    StateNotifierProvider<DocumentNotifier, DocumentState>(
        (_) => DocumentNotifier());
