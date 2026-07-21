import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../entities/user_entity.dart';
import '../../repositories/user_repository.dart';
import '../../../core/errors/failures/failure.dart';

class GetUserProfileUseCase {
  final UserRepository repository;

  GetUserProfileUseCase(this.repository);

  Future<Either<Failure, UserEntity?>> call(GetUserProfileParams params) {
    return repository.getUserById(params.userId);
  }
}

class GetUserProfileParams extends Equatable {
  final String userId;

  const GetUserProfileParams({required this.userId});

  @override
  List<Object> get props => [userId];
}
