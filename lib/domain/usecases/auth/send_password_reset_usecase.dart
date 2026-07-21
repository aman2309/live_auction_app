import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../repositories/auth_repository.dart';
import '../../../core/errors/failures/failure.dart';

class SendPasswordResetUseCase {
  final AuthRepository repository;
  SendPasswordResetUseCase(this.repository);

  Future<Either<Failure, void>> call(SendPasswordResetParams params) {
    return repository.sendPasswordResetEmail(params.email);
  }
}

class SendPasswordResetParams extends Equatable {
  final String email;
  const SendPasswordResetParams({required this.email});
  @override
  List<Object> get props => [email];
}
