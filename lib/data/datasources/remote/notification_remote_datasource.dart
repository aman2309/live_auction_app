import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/notification_model.dart';

abstract class NotificationRemoteDataSource {
  Future<List<NotificationModel>> getNotifications({
    required String userId,
    int limit = 20,
    DocumentSnapshot? startAfter,
    bool? unreadOnly,
  });
  Stream<List<NotificationModel>> streamNotifications(String userId);
  Stream<int> streamUnreadCount(String userId);
  Future<void> markAsRead(String notificationId);
  Future<void> markAllAsRead(String userId);
  Future<void> deleteNotification(String notificationId);
}
