import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../domain/entities/auction_entity.dart';
import '../../../config/routes/route_names.dart';
import '../common/cached_image.dart';
import 'auction_status_badge.dart';
import 'auction_timer.dart';

class AuctionCard extends StatelessWidget {
  final AuctionEntity auction;

  const AuctionCard({super.key, required this.auction});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(RouteNames.auctionDetailsPath(auction.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                SizedBox(
                  height: 180,
                  width: double.infinity,
                  child: auction.images.isNotEmpty
                      ? CachedImage(
                          imageUrl: auction.images.first,
                          width: double.infinity,
                          height: 180,
                        )
                      : Container(
                          color: Colors.grey[200],
                          child: const Icon(Icons.image,
                              size: 48, color: Colors.grey),
                        ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: AuctionStatusBadge(status: auction.status),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    auction.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Current Bid',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          Text(
                            '\$${auction.currentPrice.toStringAsFixed(2)}',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                      if (auction.isActive)
                        AuctionTimer(endTime: auction.endTime),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
