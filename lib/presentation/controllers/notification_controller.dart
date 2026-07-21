import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/usecases/notification/get_notifications_usecase.dart';
import '../../domain/usecases/notification/stream_notifications_usecase.dart';
import '../../domain/usecases/notification/stream_unread_count_usecase.dart';
import '../../domain/usecases/notification/mark_notification_read_usecase.dart';
import '../../domain/usecases/notification/mark_all_notifications_read_usecase.dart';

class NotificationState {
  final List<NotificationEntity> notifications;
  final bool isLoading;
  final int unreadCount;
  final String? error;

  const NotificationState({
    this.notifications = const [],
    this.isLoading = true,
    this.unreadCount = 0,
    this.error,
  });

  NotificationState copyWith({
    List<NotificationEntity>? notifications,
    bool? isLoading,
    int? unreadCount,
    String? error,
    bool clearError = false,
  }) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
      isLoading: isLoading ?? this.isLoading,
      unreadCount: unreadCount ?? this.unreadCount,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class NotificationController extends StateNotifier<NotificationState> {
  final GetNotificationsUseCase _getNotificationsUseCase;
  final StreamNotificationsUseCase _streamNotificationsUseCase;
  final StreamUnreadCountUseCase _streamUnreadCountUseCase;
  final MarkNotificationReadUseCase _markNotificationReadUseCase;
  final MarkAllNotificationsReadUseCase _markAllNotificationsReadUseCase;

  StreamSubscription<List<NotificationEntity>>? _notificationsSub;
  StreamSubscription<int>? _unreadCountSub;
  String? _currentUserId;

  NotificationController({
    required GetNotificationsUseCase getNotificationsUseCase,
    required StreamNotificationsUseCase streamNotificationsUseCase,
    required StreamUnreadCountUseCase streamUnreadCountUseCase,
    required MarkNotificationReadUseCase markNotificationReadUseCase,
    required MarkAllNotificationsReadUseCase markAllNotificationsReadUseCase,
  })  : _getNotificationsUseCase = getNotificationsUseCase,
        _streamNotificationsUseCase = streamNotificationsUseCase,
        _streamUnreadCountUseCase = streamUnreadCountUseCase,
        _markNotificationReadUseCase = markNotificationReadUseCase,
        _markAllNotificationsReadUseCase = markAllNotificationsReadUseCase,
        super(const NotificationState());

  void startListening(String userId) {
    if (_currentUserId == userId && _notificationsSub != null) return;
    _currentUserId = userId;
    _disposeStreams();

    _notificationsSub = _streamNotificationsUseCase(userId).listen(
      (notifications) {
        state = state.copyWith(
          notifications: notifications,
          isLoading: false,
          clearError: true,
        );
      },
      onError: (e) {
        state = state.copyWith(
          isLoading: false,
          error: e.toString(),
        );
      },
    );

    _unreadCountSub = _streamUnreadCountUseCase(userId).listen(
      (count) {
        state = state.copyWith(unreadCount: count);
      },
    );
  }

  Future<void> refresh() async {
    if (_currentUserId == null) return;
    state = state.copyWith(isLoading: true);
    final result = await _getNotificationsUseCase(
      GetNotificationsParams(userId: _currentUserId!),
    );
    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        error: failure.message,
      ),
      (notifications) => state = state.copyWith(
        notifications: notifications,
        isLoading: false,
      ),
    );
  }

  Future<void> markAsRead(String notificationId) async {
    await _markNotificationReadUseCase(notificationId);
  }

  Future<void> markAllAsRead() async {
    if (_currentUserId == null) return;
    await _markAllNotificationsReadUseCase(_currentUserId!);
  }

  void _disposeStreams() {
    _notificationsSub?.cancel();
    _unreadCountSub?.cancel();
    _notificationsSub = null;
    _unreadCountSub = null;
  }

  @override
  void dispose() {
    _disposeStreams();
    super.dispose();
  }
}
