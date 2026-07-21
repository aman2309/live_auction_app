import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/remote/auth_remote_datasource.dart';
import '../models/user_model.dart';
import '../../core/errors/failures/failure.dart';
import '../../core/errors/failures/failure_mapper.dart';
import '../../core/network/network_info.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource authRemoteDataSource;
  final NetworkInfo networkInfo;

  AuthRepositoryImpl({
    required this.authRemoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, UserEntity>> signIn({
    required String email,
    required String password,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final user = await authRemoteDataSource.signIn(
        email: email,
        password: password,
      );
      final profile = await authRemoteDataSource.getCurrentUserProfile();
      return Right(
        profile ??
            UserEntity(
              id: user.uid,
              email: user.email ?? '',
              displayName: user.displayName ?? user.email ?? '',
              photoURL: user.photoURL,
              emailVerified: user.emailVerified,
              createdAt: user.metadata.creationTime ?? DateTime.now(),
              updatedAt: user.metadata.creationTime ?? DateTime.now(),
            ),
      );
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final user = await authRemoteDataSource.signUp(
        email: email,
        password: password,
      );
      final userModel = UserModel(
        id: user.uid,
        email: email,
        displayName: displayName,
        emailVerified: user.emailVerified,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await authRemoteDataSource.saveUserProfile(userModel);
      await authRemoteDataSource.sendEmailVerification();
      return Right(userModel);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await authRemoteDataSource.signOut();
      return const Right(null);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, void>> sendPasswordResetEmail(String email) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      await authRemoteDataSource.sendPasswordResetEmail(email);
      return const Right(null);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, void>> sendEmailVerification() async {
    try {
      await authRemoteDataSource.sendEmailVerification();
      return const Right(null);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, bool>> checkEmailVerified() async {
    try {
      await authRemoteDataSource.reloadUser();
      final verified = authRemoteDataSource.isEmailVerified;
      return Right(verified);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    try {
      final profile = await authRemoteDataSource.getCurrentUserProfile();
      return Right(profile);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  @override
  Stream<UserEntity?> get authStateChanges {
    return authRemoteDataSource.authStateChanges.asyncExpand((user) async* {
      if (user == null) {
        yield null;
        return;
      }
      await user.reload();
      final profile = await authRemoteDataSource.getCurrentUserProfile();
      yield profile ??
          UserEntity(
            id: user.uid,
            email: user.email ?? '',
            displayName: user.displayName ?? user.email ?? '',
            photoURL: user.photoURL,
            emailVerified: user.emailVerified,
            createdAt: user.metadata.creationTime ?? DateTime.now(),
            updatedAt: user.metadata.creationTime ?? DateTime.now(),
          );
    });
  }
}
