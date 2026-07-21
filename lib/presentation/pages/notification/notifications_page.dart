import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../domain/entities/notification_entity.dart';
import '../../../config/routes/route_names.dart';
import '../../../core/extensions/date_extensions.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/error_widget.dart';

class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startListening();
    });
  }

  void _startListening() {
    final authState = ref.read(authControllerProvider);
    final userId = authState.user?.id;
    if (userId != null) {
      ref.read(notificationControllerProvider.notifier).startListening(userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifications = ref.watch(
      notificationControllerProvider.select((s) => s.notifications),
    );
    final unreadCount = ref.watch(
      notificationControllerProvider.select((s) => s.unreadCount),
    );
    final isLoading = ref.watch(
      notificationControllerProvider.select((s) => s.isLoading),
    );
    final error = ref.watch(
      notificationControllerProvider.select((s) => s.error),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: () => ref
                  .read(notificationControllerProvider.notifier)
                  .markAllAsRead(),
              child: const Text('Mark all read'),
            ),
          if (notifications.isNotEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Text(
                  '$unreadCount unread',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                      ),
                ),
              ),
            ),
        ],
      ),
      body: _buildBody(context, notifications, unreadCount, isLoading, error),
    );
  }

  Widget _buildBody(
    BuildContext context,
    List<NotificationEntity> notifications,
    int unreadCount,
    bool isLoading,
    String? error,
  ) {
    if (isLoading) {
      return const Center(child: LoadingIndicator());
    }

    if (error != null && notifications.isEmpty) {
      return CustomErrorWidget(
        message: error,
        onRetry: () => ref
            .read(notificationControllerProvider.notifier)
            .refresh(),
      );
    }

    if (notifications.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.notifications_off_outlined,
        title: 'No notifications',
        subtitle:
            "You're all caught up! Notifications about your auctions and bids will appear here.",
      );
    }

    return RefreshIndicator(
      onRefresh: () =>
          ref.read(notificationControllerProvider.notifier).refresh(),
      child: ListView.separated(
        itemCount: notifications.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final notif = notifications[index];
          return RepaintBoundary(
            child: _NotificationTile(
              notification: notif,
              onTap: () => _handleTap(context, notif),
            ),
          );
        },
      ),
    );
  }

  void _handleTap(BuildContext context, NotificationEntity notification) {
    ref
        .read(notificationControllerProvider.notifier)
        .markAsRead(notification.id);

    if (notification.referenceId != null) {
      switch (notification.type) {
        case 'bid_placed':
        case 'outbid':
        case 'auction_ended':
        case 'auction_won':
        case 'auction_started':
        case 'auction_ending_soon':
        case 'auction_confirmed':
        case 'winner_disputed':
          context.push(RouteNames.auctionDetailsPath(notification.referenceId!));
          break;
      }
    }
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationEntity notification;
  final VoidCallback onTap;

  const _NotificationTile({
    required this.notification,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconData = _iconForType(notification.type);
    final iconColor = _colorForType(notification.type);

    return Material(
      color: notification.isRead ? null : theme.colorScheme.primary.withOpacity(0.04),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(iconData, size: 20, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: notification.isRead
                                  ? FontWeight.w500
                                  : FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (!notification.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(left: 8),
                            decoration: const BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      notification.body,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.createdAt.timeAgo,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey[400],
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'bid_placed':
        return Icons.gavel;
      case 'outbid':
        return Icons.trending_up;
      case 'auction_won':
        return Icons.emoji_events;
      case 'auction_ended':
        return Icons.timer_off;
      case 'auction_started':
        return Icons.play_circle_outline;
      case 'auction_ending_soon':
        return Icons.hourglass_bottom;
      case 'auction_confirmed':
        return Icons.check_circle_outline;
      case 'winner_disputed':
        return Icons.warning_amber_outlined;
      default:
        return Icons.notifications;
    }
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'bid_placed':
        return Colors.blue;
      case 'outbid':
        return Colors.orange;
      case 'auction_won':
        return Colors.green;
      case 'auction_ended':
        return Colors.red;
      case 'auction_started':
        return Colors.teal;
      case 'auction_ending_soon':
        return Colors.deepOrange;
      case 'auction_confirmed':
        return Colors.indigo;
      case 'winner_disputed':
        return Colors.red.shade700;
      default:
        return Colors.grey;
    }
  }
}
