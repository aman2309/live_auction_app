import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/di_container.dart';
import '../controllers/notification_controller.dart';

final notificationControllerProvider =
    StateNotifierProvider<NotificationController, NotificationState>((ref) {
  throw UnimplementedError('Override in di_container');
});

final unreadNotificationCountProvider = Provider<int>((ref) {
  final state = ref.watch(notificationControllerProvider);
  return state.unreadCount;
});
