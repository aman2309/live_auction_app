import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../repositories/user_repository.dart';
import '../../../core/errors/failures/failure.dart';

class UploadProfileImageUseCase {
  final UserRepository repository;

  UploadProfileImageUseCase(this.repository);

  Future<Either<Failure, String>> call(UploadProfileImageParams params) {
    return repository.uploadProfileImage(params.userId, params.image);
  }
}

class UploadProfileImageParams extends Equatable {
  final String userId;
  final File image;

  const UploadProfileImageParams({required this.userId, required this.image});

  @override
  List<Object> get props => [userId, image];
}
