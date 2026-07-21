import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../entities/user_entity.dart';
import '../../repositories/user_repository.dart';
import '../../../core/errors/failures/failure.dart';

class SyncUserProfileUseCase {
  final UserRepository repository;

  SyncUserProfileUseCase(this.repository);

  Future<Either<Failure, UserEntity>> call(SyncUserProfileParams params) {
    return repository.syncUserProfile(
      uid: params.uid,
      email: params.email,
      displayName: params.displayName,
      photoURL: params.photoURL,
      emailVerified: params.emailVerified,
    );
  }
}

class SyncUserProfileParams extends Equatable {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoURL;
  final bool? emailVerified;

  const SyncUserProfileParams({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoURL,
    this.emailVerified,
  });

  @override
  List<Object?> get props => [uid, email, displayName, photoURL, emailVerified];
}
