import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

abstract class StorageService {
  Future<String> uploadFile({
    required File file,
    required String path,
    Map<String, String>? metadata,
  });
  Future<void> deleteFile(String path);
  Future<String> getDownloadURL(String path);
}
