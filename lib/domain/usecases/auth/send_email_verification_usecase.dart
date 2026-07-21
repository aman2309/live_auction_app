import 'package:dartz/dartz.dart';
import '../../repositories/auth_repository.dart';
import '../../../core/errors/failures/failure.dart';

class SendEmailVerificationUseCase {
  final AuthRepository repository;
  SendEmailVerificationUseCase(this.repository);

  Future<Either<Failure, void>> call() {
    return repository.sendEmailVerification();
  }
}
