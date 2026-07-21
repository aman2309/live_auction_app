import 'package:flutter/material.dart';
import '../../../domain/entities/bid_entity.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/extensions/num_extensions.dart';
import '../../../core/extensions/date_extensions.dart';
import '../common/avatar_widget.dart';

class BidHistoryItem extends StatelessWidget {
  final BidEntity bid;
  final int rank;
  final bool isCurrentUser;

  const BidHistoryItem({
    super.key,
    required this.bid,
    required this.rank,
    this.isCurrentUser = false,
  });

  @override
  Widget build(BuildContext context) {
    final isWinning = bid.isWinning;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isWinning
            ? Colors.green[50]
            : isCurrentUser
                ? theme.colorScheme.primary.withOpacity(0.04)
                : null,
        border: Border(
          bottom: BorderSide(
            color: theme.dividerColor.withOpacity(0.1),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          _buildRankBadge(context),
          const SizedBox(width: 12),
          AvatarWidget(
            photoURL: bid.bidderPhotoURL,
            name: bid.bidderName,
            radius: 18,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        bid.bidderName ?? 'Anonymous',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isWinning) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Highest',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                    if (isCurrentUser && !isWinning) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'You',
                          style: TextStyle(
                            color: theme.colorScheme.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  bid.createdAt.timeAgo,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                bid.amount.toCurrencyString,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: isWinning ? Colors.green[700] : null,
                ),
              ),
              Text(
                Formatters.formatDateTime(bid.createdAt),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.grey[400],
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRankBadge(BuildContext context) {
    final theme = Theme.of(context);
    Color bgColor;
    Color textColor;

    if (rank == 1) {
      bgColor = Colors.amber;
      textColor = Colors.white;
    } else if (rank == 2) {
      bgColor = Colors.grey[300]!;
      textColor = Colors.grey[700]!;
    } else if (rank == 3) {
      bgColor = Colors.orange[200]!;
      textColor = Colors.orange[800]!;
    } else {
      bgColor = theme.colorScheme.surface;
      textColor = theme.colorScheme.onSurface.withOpacity(0.5);
    }

    return SizedBox(
      width: 28,
      height: 28,
      child: Center(
        child: Text(
          '$rank',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
      ),
    );
  }
}
