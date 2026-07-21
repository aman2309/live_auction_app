import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../entities/user_entity.dart';
import '../../repositories/auth_repository.dart';
import '../../../core/errors/failures/failure.dart';

class SignUpUseCase {
  final AuthRepository repository;
  SignUpUseCase(this.repository);

  Future<Either<Failure, UserEntity>> call(SignUpParams params) {
    return repository.signUp(
      email: params.email,
      password: params.password,
      displayName: params.displayName,
    );
  }
}

class SignUpParams extends Equatable {
  final String email;
  final String password;
  final String displayName;
  const SignUpParams({
    required this.email,
    required this.password,
    required this.displayName,
  });
  @override
  List<Object> get props => [email, password, displayName];
}
