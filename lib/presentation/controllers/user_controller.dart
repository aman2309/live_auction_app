import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/user/get_user_profile_usecase.dart';
import '../../domain/usecases/user/update_user_profile_usecase.dart';
import '../../domain/usecases/user/upload_profile_image_usecase.dart';
import '../../domain/usecases/user/sync_user_profile_usecase.dart';

class UserController extends StateNotifier<AsyncValue<UserEntity?>> {
  final GetUserProfileUseCase getUserProfileUseCase;
  final UpdateUserProfileUseCase updateUserProfileUseCase;
  final UploadProfileImageUseCase uploadProfileImageUseCase;
  final SyncUserProfileUseCase syncUserProfileUseCase;

  UserController({
    required this.getUserProfileUseCase,
    required this.updateUserProfileUseCase,
    required this.uploadProfileImageUseCase,
    required this.syncUserProfileUseCase,
  }) : super(const AsyncValue.loading());

  Future<void> syncProfile({
    required String uid,
    required String email,
    String? displayName,
    String? photoURL,
    bool? emailVerified,
  }) async {
    final result = await syncUserProfileUseCase(
      SyncUserProfileParams(
        uid: uid,
        email: email,
        displayName: displayName,
        photoURL: photoURL,
        emailVerified: emailVerified,
      ),
    );
    result.fold(
      (failure) => null,
      (user) => state = AsyncValue.data(user),
    );
  }

  Future<UserEntity?> getUserById(String userId) async {
    final result = await getUserProfileUseCase(
      GetUserProfileParams(userId: userId),
    );
    return result.fold((_) => null, (user) => user);
  }

  Future<void> updateProfile(UserEntity user) async {
    state = const AsyncValue.loading();
    final result = await updateUserProfileUseCase(
      UpdateUserProfileParams(user: user),
    );
    result.fold(
      (failure) => state = AsyncValue.error(failure.message, StackTrace.current),
      (_) => state = AsyncValue.data(user),
    );
  }

  Future<String?> uploadImage(String userId, File image) async {
    final result = await uploadProfileImageUseCase(
      UploadProfileImageParams(userId: userId, image: image),
    );
    return result.fold((_) => null, (url) => url);
  }
}
