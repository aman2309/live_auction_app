import '../../repositories/notification_repository.dart';

class StreamUnreadCountUseCase {
  final NotificationRepository repository;

  StreamUnreadCountUseCase(this.repository);

  Stream<int> call(String userId) {
    return repository.streamUnreadCount(userId);
  }
}
