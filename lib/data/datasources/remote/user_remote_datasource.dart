import 'dart:io';
import '../../models/user_model.dart';

abstract class UserRemoteDataSource {
  Future<UserModel?> getUserById(String id);
  Future<void> updateUser(UserModel user);
  Future<String> uploadProfileImage(String userId, File image);
  Future<List<UserModel>> searchUsers(String query);
  Future<void> updateFcmToken(String userId, String token);
  Future<UserModel> syncUserProfile({
    required String uid,
    required String email,
    String? displayName,
    String? photoURL,
    bool? emailVerified,
  });
}
