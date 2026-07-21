import '../../entities/notification_entity.dart';
import '../../repositories/notification_repository.dart';

class StreamNotificationsUseCase {
  final NotificationRepository repository;

  StreamNotificationsUseCase(this.repository);

  Stream<List<NotificationEntity>> call(String userId) {
    return repository.streamNotifications(userId);
  }
}
