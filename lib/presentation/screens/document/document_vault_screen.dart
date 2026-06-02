import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/extensions/context_extension.dart';
import '../../../domain/usecases/document/upload_document_usecase.dart';
import '../../providers/document_provider.dart';
import '../../widgets/common/app_card.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/loading_overlay.dart';

class DocumentVaultScreen extends ConsumerStatefulWidget {
  const DocumentVaultScreen({super.key});

  @override
  ConsumerState<DocumentVaultScreen> createState() =>
      _DocumentVaultScreenState();
}

class _DocumentVaultScreenState
    extends ConsumerState<DocumentVaultScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(documentNotifierProvider.notifier).loadDocuments();
    });
  }

  Future<void> _pickAndUpload() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.any,
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;
    if (file.bytes == null) {
      context.showErrorSnackBar('Could not read file');
      return;
    }

    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;

    final ok = await ref
        .read(documentNotifierProvider.notifier)
        .uploadDocument(
          UploadDocumentParams(
            userId: userId,
            fileBytes: file.bytes!,
            fileName: file.name,
            mimeType: file.extension != null
                ? 'application/${file.extension}'
                : 'application/octet-stream',
          ),
        );

    if (!mounted) return;
    if (ok) {
      context.showSuccessSnackBar('Document uploaded securely ✓');
    } else {
      context.showErrorSnackBar('Upload failed');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(documentNotifierProvider);

    return LoadingOverlay(
      isLoading: state.isUploading,
      label: 'Encrypting & uploading…',
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Document Vault'),
          actions: [
            IconButton(
              icon: const Icon(Icons.upload_file_rounded),
              tooltip: 'Upload document',
              onPressed: _pickAndUpload,
            ),
          ],
        ),
        body: state.isLoading
            ? const Padding(
                padding: EdgeInsets.all(16),
                child: LoadingList(itemCount: 6),
              )
            : state.documents.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.folder_special_outlined,
                    title: 'Vault is empty',
                    subtitle:
                        'Store important documents here, encrypted and secure.',
                    actionLabel: 'Upload Document',
                    onAction: _pickAndUpload,
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.0,
                    ),
                    itemCount: state.documents.length,
                    itemBuilder: (_, i) {
                      final doc = state.documents[i];
                      return AppCard(
                        onTap: () {},
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _iconForMime(doc.mimeType),
                              size: 40,
                              color: AppColors.primary,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              doc.fileName,
                              style: AppTextStyles.labelMedium,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              doc.fileSizeFormatted,
                              style: AppTextStyles.labelSmall
                                  .copyWith(color: AppColors.textHint),
                            ),
                            const SizedBox(height: 4),
                            if (doc.isEncrypted)
                              const Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.lock_rounded,
                                      size: 10,
                                      color: AppColors.success),
                                  SizedBox(width: 3),
                                  Text(
                                    'Encrypted',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 9,
                                      color: AppColors.success,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }

  IconData _iconForMime(String? mime) {
    if (mime == null) return Icons.insert_drive_file_outlined;
    if (mime.contains('pdf')) return Icons.picture_as_pdf_outlined;
    if (mime.contains('image')) return Icons.image_outlined;
    if (mime.contains('word') || mime.contains('document')) {
      return Icons.description_outlined;
    }
    return Icons.insert_drive_file_outlined;
  }
}
