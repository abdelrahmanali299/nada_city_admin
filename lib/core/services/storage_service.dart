import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as path;
import 'package:uuid/uuid.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final _uuid = const Uuid();

  /// Upload any file and return download URL + file size string
  Future<({String url, String fileSize})> uploadFile({
    required File file,
    required String chatId,
    String folder = 'files',
    void Function(double progress)? onProgress,
  }) async {
    final ext = path.extension(file.path);
    final fileName = '${_uuid.v4()}$ext';
    final ref = _storage.ref('chats/$chatId/$folder/$fileName');

    final uploadTask = ref.putFile(file);

    if (onProgress != null) {
      uploadTask.snapshotEvents.listen((snap) {
        final progress = snap.bytesTransferred / snap.totalBytes;
        onProgress(progress);
      });
    }

    await uploadTask;
    final url = await ref.getDownloadURL();

    // Calculate size
    final bytes = await file.length();
    final sizeStr = _formatSize(bytes);

    return (url: url, fileSize: sizeStr);
  }

  /// Upload image and return download URL
  Future<String> uploadImage({
    required File imageFile,
    required String chatId,
    void Function(double progress)? onProgress,
  }) async {
    final result = await uploadFile(
      file: imageFile,
      chatId: chatId,
      folder: 'images',
      onProgress: onProgress,
    );
    return result.url;
  }

  /// Delete a file by its download URL
  Future<void> deleteFile(String fileUrl) async {
    try {
      final ref = _storage.refFromURL(fileUrl);
      await ref.delete();
    } catch (_) {
      // File might already be deleted
    }
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
