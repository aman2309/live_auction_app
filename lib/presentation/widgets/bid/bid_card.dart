import 'package:flutter/material.dart';
import '../../../domain/entities/bid_entity.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/extensions/num_extensions.dart';
import '../../../core/extensions/date_extensions.dart';
import '../common/avatar_widget.dart';

class BidCard extends StatelessWidget {
  final BidEntity bid;
  final bool showHighestBadge;

  const BidCard({
    super.key,
    required this.bid,
    this.showHighestBadge = true,
  });

  @override
  Widget build(BuildContext context) {
    final isWinning = bid.isWinning;

    return Card(
      color: isWinning ? Colors.green[50] : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isWinning
            ? BorderSide(color: Colors.green[300]!)
            : BorderSide.none,
      ),
      child: ListTile(
        leading: Stack(
          children: [
            AvatarWidget(
              photoURL: bid.bidderPhotoURL,
              name: bid.bidderName,
              radius: 20,
            ),
            if (isWinning && showHighestBadge)
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    size: 12,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                bid.bidderName ?? 'Anonymous',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            if (isWinning)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Highest',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Text(
          bid.createdAt.timeAgo,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        trailing: Text(
          bid.amount.toCurrencyString,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: isWinning ? Colors.green[700] : null,
              ),
        ),
      ),
    );
  }
}
