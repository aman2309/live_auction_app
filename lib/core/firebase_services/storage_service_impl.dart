import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'storage_service.dart';
import '../errors/exceptions/app_exceptions.dart';

class StorageServiceImpl implements StorageService {
  final FirebaseStorage _storage;

  StorageServiceImpl({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  @override
  Future<String> uploadFile({
    required File file,
    required String path,
    Map<String, String>? metadata,
  }) async {
    try {
      final ref = _storage.ref().child(path);
      final uploadTask = ref.putFile(
        file,
        SettableMetadata(customMetadata: metadata),
      );
      final snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      throw StorageException(message: 'Failed to upload file: $e');
    }
  }

  @override
  Future<void> deleteFile(String path) async {
    try {
      await _storage.ref().child(path).delete();
    } catch (e) {
      throw StorageException(message: 'Failed to delete file: $e');
    }
  }

  @override
  Future<String> getDownloadURL(String path) async {
    try {
      return await _storage.ref().child(path).getDownloadURL();
    } catch (e) {
      throw StorageException(message: 'Failed to get download URL: $e');
    }
  }
}
