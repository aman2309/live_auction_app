import 'package:dartz/dartz.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/remote/notification_remote_datasource.dart';
import '../../core/errors/failures/failure.dart';
import '../../core/errors/failures/failure_mapper.dart';
import '../../core/network/network_info.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationRemoteDataSource notificationRemoteDataSource;
  final NetworkInfo networkInfo;

  NotificationRepositoryImpl({
    required this.notificationRemoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<NotificationEntity>>> getNotifications({
    required String userId,
    int limit = 20,
    bool? unreadOnly,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final notifications = await notificationRemoteDataSource.getNotifications(
        userId: userId,
        limit: limit,
        unreadOnly: unreadOnly,
      );
      return Right(notifications);
    } catch (e) {
      return Left(FailureMapper.fromException(e as Exception));
    }
  }

  @override
  Stream<List<NotificationEntity>> streamNotifications(String userId) {
    return notificationRemoteDataSource.streamNotifications(userId);
  }

  @override
  Stream<int> streamUnreadCount(String userId) {
    return notificationRemoteDataSource.streamUnreadCount(userId);
  }

  @override
  Future<Either<Failure, void>> markAsRead(String notificationId) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      await notificationRemoteDataSource.markAsRead(notificationId);
      return const Right(null);
    } catch (e) {
      return Left(FailureMapper.fromException(e as Exception));
    }
  }

  @override
  Future<Either<Failure, void>> markAllAsRead(String userId) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      await notificationRemoteDataSource.markAllAsRead(userId);
      return const Right(null);
    } catch (e) {
      return Left(FailureMapper.fromException(e as Exception));
    }
  }

  @override
  Future<Either<Failure, void>> deleteNotification(String notificationId) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      await notificationRemoteDataSource.deleteNotification(notificationId);
      return const Right(null);
    } catch (e) {
      return Left(FailureMapper.fromException(e as Exception));
    }
  }
}
