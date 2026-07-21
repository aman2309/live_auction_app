import 'package:cloud_firestore/cloud_firestore.dart';
import 'notification_remote_datasource.dart';
import '../../models/notification_model.dart';
import '../../../core/firebase_services/firestore_service.dart';
import '../../../core/constants/firestore_constants.dart';
import '../../../core/errors/exceptions/app_exceptions.dart';
import '../../../core/utils/logger.dart';

class NotificationRemoteDataSourceImpl implements NotificationRemoteDataSource {
  final FirestoreService firestoreService;

  NotificationRemoteDataSourceImpl({required this.firestoreService});

  @override
  Future<List<NotificationModel>> getNotifications({
    required String userId,
    int limit = 20,
    DocumentSnapshot? startAfter,
    bool? unreadOnly,
  }) async {
    try {
      if (unreadOnly == true) {
        final result = await firestoreService.getDocuments(
          collection: FirestoreConstants.notificationsCollection,
          field: FirestoreConstants.userIdField,
          isEqualTo: userId,
          orderBy: FirestoreConstants.createdAtField,
          descending: true,
          limit: limit,
          startAfter: startAfter,
          selectFields: [
            FirestoreConstants.userIdField,
            FirestoreConstants.isReadField,
          ],
        );
        return result.docs
            .where((doc) => !((doc.data() as Map<String, dynamic>?)?[FirestoreConstants.isReadField] ?? false))
            .map((doc) => NotificationModel.fromFirestore(doc))
            .toList();
      }

      final result = await firestoreService.getDocuments(
        collection: FirestoreConstants.notificationsCollection,
        field: FirestoreConstants.userIdField,
        isEqualTo: userId,
        orderBy: FirestoreConstants.createdAtField,
        descending: true,
        limit: limit,
        startAfter: startAfter,
        selectFields: [
          FirestoreConstants.userIdField,
          FirestoreConstants.titleField,
          FirestoreConstants.bodyField,
          FirestoreConstants.typeField,
          FirestoreConstants.referenceIdField,
          FirestoreConstants.isReadField,
          FirestoreConstants.createdAtField,
        ],
      );
      return result.docs
          .map((doc) => NotificationModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Stream<List<NotificationModel>> streamNotifications(String userId) {
    return firestoreService
        .collectionStream(
          collection: FirestoreConstants.notificationsCollection,
          field: FirestoreConstants.userIdField,
          isEqualTo: userId,
          orderBy: FirestoreConstants.createdAtField,
          descending: true,
          limit: 50,
          selectFields: [
            FirestoreConstants.userIdField,
            FirestoreConstants.titleField,
            FirestoreConstants.bodyField,
            FirestoreConstants.typeField,
            FirestoreConstants.referenceIdField,
            FirestoreConstants.isReadField,
            FirestoreConstants.createdAtField,
          ],
        )
        .map((snapshot) => snapshot.docs
            .map((doc) => NotificationModel.fromFirestore(doc))
            .toList());
  }

  @override
  Stream<int> streamUnreadCount(String userId) {
    return firestoreService
        .collectionStream(
          collection: FirestoreConstants.notificationsCollection,
          field: FirestoreConstants.userIdField,
          isEqualTo: userId,
          selectFields: [FirestoreConstants.isReadField],
        )
        .map((snapshot) => snapshot.docs
            .where((doc) =>
                !((doc.data() as Map<String, dynamic>?)?[FirestoreConstants.isReadField] ?? false))
            .length);
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    try {
      await firestoreService.updateDocument(
        collection: FirestoreConstants.notificationsCollection,
        docId: notificationId,
        data: {
          FirestoreConstants.isReadField: true,
        },
      );
      Logger.info('Notification $notificationId marked as read');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> markAllAsRead(String userId) async {
    try {
      final batch = FirebaseFirestore.instance.batch();
      final unread = await FirebaseFirestore.instance
          .collection(FirestoreConstants.notificationsCollection)
          .where(FirestoreConstants.userIdField, isEqualTo: userId)
          .where(FirestoreConstants.isReadField, isEqualTo: false)
          .get();

      for (final doc in unread.docs) {
        batch.update(doc.reference, {
          FirestoreConstants.isReadField: true,
          FirestoreConstants.updatedAtField: FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();
      Logger.info('All notifications marked as read for user $userId');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    try {
      await firestoreService.deleteDocument(
        collection: FirestoreConstants.notificationsCollection,
        docId: notificationId,
      );
      Logger.info('Notification $notificationId deleted');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
