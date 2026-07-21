import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/remote/user_remote_datasource.dart';
import '../models/user_model.dart';
import '../../core/errors/failures/failure.dart';
import '../../core/errors/failures/failure_mapper.dart';
import '../../core/network/network_info.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource userRemoteDataSource;
  final NetworkInfo networkInfo;

  UserRepositoryImpl({
    required this.userRemoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, UserEntity?>> getUserById(String id) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final user = await userRemoteDataSource.getUserById(id);
      return Right(user);
    } catch (e) {
      return Left(FailureMapper.fromException(e as Exception));
    }
  }

  @override
  Future<Either<Failure, void>> updateUser(UserEntity user) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final model = UserModel.fromUserEntity(user);
      await userRemoteDataSource.updateUser(model);
      return const Right(null);
    } catch (e) {
      return Left(FailureMapper.fromException(e as Exception));
    }
  }

  @override
  Future<Either<Failure, String>> uploadProfileImage(
      String userId, File image) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final url = await userRemoteDataSource.uploadProfileImage(userId, image);
      return Right(url);
    } catch (e) {
      return Left(FailureMapper.fromException(e as Exception));
    }
  }

  @override
  Future<Either<Failure, List<UserEntity>>> searchUsers(String query) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final users = await userRemoteDataSource.searchUsers(query);
      return Right(users);
    } catch (e) {
      return Left(FailureMapper.fromException(e as Exception));
    }
  }

  @override
  Future<Either<Failure, void>> updateFcmToken(
      String userId, String token) async {
    try {
      await userRemoteDataSource.updateFcmToken(userId, token);
      return const Right(null);
    } catch (e) {
      return Left(FailureMapper.fromException(e as Exception));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> syncUserProfile({
    required String uid,
    required String email,
    String? displayName,
    String? photoURL,
    bool? emailVerified,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final user = await userRemoteDataSource.syncUserProfile(
        uid: uid,
        email: email,
        displayName: displayName,
        photoURL: photoURL,
        emailVerified: emailVerified,
      );
      return Right(user);
    } catch (e) {
      return Left(FailureMapper.fromException(e as Exception));
    }
  }
}
