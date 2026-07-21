import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'user_remote_datasource.dart';
import '../../models/user_model.dart';
import '../../../core/firebase_services/firestore_service.dart';
import '../../../core/firebase_services/storage_service.dart';
import '../../../core/constants/firestore_constants.dart';
import '../../../core/errors/exceptions/app_exceptions.dart';
import '../../../domain/entities/user_entity.dart';

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  final FirestoreService firestoreService;
  final StorageService storageService;

  UserRemoteDataSourceImpl({
    required this.firestoreService,
    required this.storageService,
  });

  @override
  Future<UserModel?> getUserById(String id) async {
    try {
      final doc = await firestoreService.getDocument(
        collection: FirestoreConstants.usersCollection,
        docId: id,
      );
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> updateUser(UserModel user) async {
    try {
      await firestoreService.updateDocument(
        collection: FirestoreConstants.usersCollection,
        docId: user.id,
        data: user.toMap(),
      );
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<String> uploadProfileImage(String userId, File image) async {
    try {
      final path = 'profile_images/$userId/${DateTime.now().millisecondsSinceEpoch}';
      return await storageService.uploadFile(file: image, path: path);
    } catch (e) {
      throw StorageException(message: e.toString());
    }
  }

  @override
  Future<List<UserModel>> searchUsers(String query) async {
    try {
      final result = await firestoreService.getDocuments(
        collection: FirestoreConstants.usersCollection,
        field: FirestoreConstants.displayNameField,
        isEqualTo: query,
      );
      return result.docs
          .map((doc) => UserModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> updateFcmToken(String userId, String token) async {
    try {
      await firestoreService.updateDocument(
        collection: FirestoreConstants.usersCollection,
        docId: userId,
        data: {FirestoreConstants.fcmTokenField: token},
      );
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<UserModel> syncUserProfile({
    required String uid,
    required String email,
    String? displayName,
    String? photoURL,
    bool? emailVerified,
  }) async {
    try {
      final doc = await firestoreService.getDocument(
        collection: FirestoreConstants.usersCollection,
        docId: uid,
      );

      if (doc.exists) {
        final existing = UserModel.fromFirestore(doc);
        final synced = existing.copyWith(
          email: email,
          displayName: displayName ?? existing.displayName,
          photoURL: photoURL ?? existing.photoURL,
          emailVerified: emailVerified ?? existing.emailVerified,
        );
        await firestoreService.setDocument(
          collection: FirestoreConstants.usersCollection,
          docId: uid,
          data: synced.toSyncMap(),
        );
        return synced;
      } else {
        final newUser = UserModel(
          id: uid,
          email: email,
          displayName: displayName ?? email.split('@').first,
          photoURL: photoURL,
          emailVerified: emailVerified ?? false,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await firestoreService.setDocument(
          collection: FirestoreConstants.usersCollection,
          docId: uid,
          data: newUser.toMap(),
        );
        return newUser;
      }
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
