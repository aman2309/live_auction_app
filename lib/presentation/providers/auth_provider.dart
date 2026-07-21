import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/auth_controller.dart';
import 'notification_provider.dart';

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) {
  throw UnimplementedError('Override in di_container');
});

final authUserProvider = Provider.autoDispose<dynamic>((ref) {
  final authState = ref.watch(authControllerProvider);
  return authState.user;
});

final notificationListenerProvider = Provider<void>((ref) {
  final authState = ref.watch(authControllerProvider);
  if (authState.isAuthenticated && authState.user != null) {
    ref
        .read(notificationControllerProvider.notifier)
        .startListening(authState.user!.id);
  }
});
