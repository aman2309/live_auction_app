import 'package:dartz/dartz.dart';
import '../../repositories/auth_repository.dart';
import '../../../core/errors/failures/failure.dart';

class CheckEmailVerifiedUseCase {
  final AuthRepository repository;
  CheckEmailVerifiedUseCase(this.repository);

  Future<Either<Failure, bool>> call() {
    return repository.checkEmailVerified();
  }
}
