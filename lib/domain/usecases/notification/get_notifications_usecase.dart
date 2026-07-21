import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../entities/notification_entity.dart';
import '../../repositories/notification_repository.dart';
import '../../../core/errors/failures/failure.dart';

class GetNotificationsUseCase {
  final NotificationRepository repository;

  GetNotificationsUseCase(this.repository);

  Future<Either<Failure, List<NotificationEntity>>> call(
      GetNotificationsParams params) {
    return repository.getNotifications(
      userId: params.userId,
      limit: params.limit,
      unreadOnly: params.unreadOnly,
    );
  }
}

class GetNotificationsParams extends Equatable {
  final String userId;
  final int limit;
  final bool? unreadOnly;

  const GetNotificationsParams({
    required this.userId,
    this.limit = 20,
    this.unreadOnly,
  });

  @override
  List<Object?> get props => [userId, limit, unreadOnly];
}
