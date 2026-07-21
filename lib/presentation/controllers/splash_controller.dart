import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

final splashControllerProvider = Provider<SplashController>((ref) {
  throw UnimplementedError('Override in di_container');
});

class SplashController {
  final AuthRepository authRepository;

  SplashController({required this.authRepository});

  Stream<UserEntity?> get authStateChanges => authRepository.authStateChanges;
}
