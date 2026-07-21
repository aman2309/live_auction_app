import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../entities/user_entity.dart';
import '../../repositories/user_repository.dart';
import '../../../core/errors/failures/failure.dart';

class UpdateUserProfileUseCase {
  final UserRepository repository;

  UpdateUserProfileUseCase(this.repository);

  Future<Either<Failure, void>> call(UpdateUserProfileParams params) {
    return repository.updateUser(params.user);
  }
}

class UpdateUserProfileParams extends Equatable {
  final UserEntity user;

  const UpdateUserProfileParams({required this.user});

  @override
  List<Object> get props => [user];
}
