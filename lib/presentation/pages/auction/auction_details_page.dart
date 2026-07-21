import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../domain/entities/auction_entity.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/extensions/num_extensions.dart';
import '../../../core/extensions/date_extensions.dart';
import '../../../core/di/di_container.dart';
import '../../../core/firebase_services/analytics_service.dart';
import '../../../config/routes/route_names.dart';
import '../../providers/auction_provider.dart';
import '../../providers/bid_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/winner_provider.dart';
import '../../widgets/auction/auction_timer.dart';
import '../../widgets/auction/auction_status_badge.dart';
import '../../widgets/bid/bid_card.dart';
import '../../widgets/bid/bid_input.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/cached_image.dart';
import '../../widgets/common/avatar_widget.dart';

class AuctionDetailsPage extends ConsumerStatefulWidget {
  final String auctionId;

  const AuctionDetailsPage({super.key, required this.auctionId});

  @override
  ConsumerState<AuctionDetailsPage> createState() =>
      _AuctionDetailsPageState();
}

class _AuctionDetailsPageState extends ConsumerState<AuctionDetailsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(bidControllerProvider.notifier).streamBids(widget.auctionId);
      sl<AnalyticsService>().logAuctionViewed(auctionId: widget.auctionId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final auctionAsync = ref.watch(
      auctionDetailsStreamProvider(widget.auctionId),
    );
    final bidCount = ref.watch(
      bidControllerProvider.select((s) => s.bids.length),
    );
    final latestBids = ref.watch(
      bidControllerProvider.select((s) => s.bids),
    );
    final userId = ref.watch(
      authControllerProvider.select((s) => s.user?.id),
    );
    final winnerAsync = ref.watch(winnerStreamProvider(widget.auctionId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Auction Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {},
          ),
        ],
      ),
      body: auctionAsync.when(
        loading: () => const Center(child: LoadingIndicator()),
        error: (error, _) => CustomErrorWidget(
          message: error.toString(),
          onRetry: () => ref.invalidate(
            auctionDetailsStreamProvider(widget.auctionId),
          ),
        ),
        data: (auction) => _buildContent(
          context,
          auction,
          latestBids,
          bidCount,
          userId,
          winnerAsync.value,
        ),
      ),
      bottomNavigationBar: auctionAsync.when(
        loading: () => const SizedBox.shrink(),
        error: (_, __) => const SizedBox.shrink(),
        data: (auction) => _buildBottomBar(context, auction, userId),
      ),
    );
  }

  Widget _buildBottomBar(
    BuildContext context,
    AuctionEntity auction,
    String? userId,
  ) {
    final isOwner = userId == auction.sellerId;
    final isActive = auction.isActive;

    if (!isActive) {
      return const SizedBox.shrink();
    }

    if (isOwner) {
      return SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16),
          color: Colors.orange[50],
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.info_outline, color: Colors.orange[700]),
              const SizedBox(width: 8),
              Text(
                'You are the seller',
                style: TextStyle(
                  color: Colors.orange[700],
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: () => _showBidSheet(context, auction),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
          ),
          child: Text(
            'Place Bid (min ${auction.minimumBid.toCurrencyString})',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    AuctionEntity auction,
    List latestBids,
    int bidCount,
    String? userId,
    dynamic winner,
  ) {
    final isOwner = userId == auction.sellerId;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 300,
            width: double.infinity,
            child: auction.images.isNotEmpty
                ? PageView.builder(
                    itemCount: auction.images.length,
                    itemBuilder: (context, index) => CachedImage(
                      imageUrl: auction.images[index],
                      width: double.infinity,
                      height: 300,
                    ),
                  )
                : Container(
                    color: Colors.grey[200],
                    child: const Icon(
                      Icons.image,
                      size: 64,
                      color: Colors.grey,
                    ),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        auction.title,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                    AuctionStatusBadge(status: auction.status),
                  ],
                ),
                const SizedBox(height: 8),
                if (auction.sellerName != null)
                  Text(
                    'Listed by ${auction.sellerName}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey,
                        ),
                  ),
                const SizedBox(height: 12),
                if (auction.isActive)
                  AuctionTimer(endTime: auction.endTime, compact: false),
                const SizedBox(height: 16),
                _buildBidCard(context, auction, bidCount),
                if (auction.status == AuctionStatus.ended)
                  _buildWinnerCard(context, auction, winner),
                if (auction.status == AuctionStatus.cancelled)
                  _buildCancelledCard(context),
                const SizedBox(height: 16),
                Text(
                  'Description',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  auction.description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                _buildBidHistorySection(context, auction, latestBids),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBidCard(
    BuildContext context,
    AuctionEntity auction,
    int bidCount,
  ) {
    final displayPrice = auction.currentPrice;
    final count = auction.bidsCount > 0 ? auction.bidsCount : bidCount;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Current Bid',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              displayPrice.toCurrencyString,
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  'Min increment: ${auction.minimumIncrement.toCurrencyString}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(width: 16),
                Text(
                  'Min bid: ${(displayPrice + auction.minimumIncrement).toCurrencyString}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Starting Price: ${auction.startingPrice.toCurrencyString}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Text(
              '$count bid${count == 1 ? '' : 's'}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWinnerCard(
    BuildContext context,
    AuctionEntity auction,
    dynamic winner,
  ) {
    final winnerName = winner?.winnerName ?? 'Anonymous';
    final winnerPhoto = winner?.winnerPhotoURL;
    final winningAmount = winner?.winningAmount ?? auction.currentPrice;

    return Card(
      color: Colors.green[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.emoji_events, color: Colors.amber[700], size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Auction Won',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      AvatarWidget(
                        photoURL: winnerPhoto,
                        name: winnerName,
                        radius: 14,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          winnerName,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Winning bid: ${winningAmount.toCurrencyString}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCancelledCard(BuildContext context) {
    return Card(
      color: Colors.red[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.cancel, color: Colors.red),
            const SizedBox(width: 12),
            Text(
              'This auction has been cancelled',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBidHistorySection(
    BuildContext context,
    AuctionEntity auction,
    List bids,
  ) {
    final sortedByTime = List.from(bids)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Bid History',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (sortedByTime.isNotEmpty)
              TextButton(
                onPressed: () => context.push(
                  RouteNames.bidHistoryPath(auction.id),
                ),
                child: const Text('View All'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (sortedByTime.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('No bids yet. Be the first to bid!'),
            ),
          )
        else
          ...sortedByTime.take(5).map(
                (bid) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: BidCard(bid: bid),
                ),
              ),
      ],
    );
  }

  void _showBidSheet(BuildContext context, AuctionEntity auction) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => BidInput(auctionId: auction.id),
    );
  }
}
