import 'dart:io';
import 'package:dartz/dartz.dart';
import '../entities/user_entity.dart';
import '../../core/errors/failures/failure.dart';

abstract class UserRepository {
  Future<Either<Failure, UserEntity?>> getUserById(String id);
  Future<Either<Failure, void>> updateUser(UserEntity user);
  Future<Either<Failure, String>> uploadProfileImage(String userId, File image);
  Future<Either<Failure, List<UserEntity>>> searchUsers(String query);
  Future<Either<Failure, void>> updateFcmToken(String userId, String token);
  Future<Either<Failure, UserEntity>> syncUserProfile({
    required String uid,
    required String email,
    String? displayName,
    String? photoURL,
    bool? emailVerified,
  });
}
