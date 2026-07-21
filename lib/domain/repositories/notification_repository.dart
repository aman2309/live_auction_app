import 'package:dartz/dartz.dart';
import '../entities/notification_entity.dart';
import '../../core/errors/failures/failure.dart';

abstract class NotificationRepository {
  Future<Either<Failure, List<NotificationEntity>>> getNotifications({
    required String userId,
    int limit = 20,
    bool? unreadOnly,
  });
  Stream<List<NotificationEntity>> streamNotifications(String userId);
  Stream<int> streamUnreadCount(String userId);
  Future<Either<Failure, void>> markAsRead(String notificationId);
  Future<Either<Failure, void>> markAllAsRead(String userId);
  Future<Either<Failure, void>> deleteNotification(String notificationId);
}
