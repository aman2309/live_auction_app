import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/user_entity.dart';
import '../controllers/user_controller.dart';

final currentUserProvider = Provider<UserEntity?>((ref) {
  final controller = ref.watch(userControllerProvider.notifier);
  final asyncValue = ref.watch(userControllerProvider);
  return asyncValue.valueOrNull;
});

final userProfileProvider =
    FutureProvider.family<UserEntity?, String>((ref, userId) async {
  final controller = ref.read(userControllerProvider.notifier);
  return controller.getUserById(userId);
});

final userControllerProvider =
    StateNotifierProvider<UserController, AsyncValue<UserEntity?>>((ref) {
  throw UnimplementedError('Override in di_container');
});
