import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/di/di_container.dart';
import '../../controllers/bid_history_controller.dart';
import '../../providers/auth_provider.dart';
import '../../controllers/auth_controller.dart';
import '../../widgets/bid/bid_history_item.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/error_widget.dart';

class BidHistoryPage extends ConsumerStatefulWidget {
  final String auctionId;

  const BidHistoryPage({super.key, required this.auctionId});

  @override
  ConsumerState<BidHistoryPage> createState() => _BidHistoryPageState();
}

class _BidHistoryPageState extends ConsumerState<BidHistoryPage> {
  late final BidHistoryController _controller;
  late final ScrollController _scrollController;
  StreamSubscription<BidHistoryState>? _stateSub;
  BidHistoryState _bidState = const BidHistoryState();

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
    _controller = BidHistoryController(
      getPaginatedBidsUseCase: sl(),
      streamBidsUseCase: sl(),
      auctionId: widget.auctionId,
    );
    _stateSub = _controller.stream.listen((state) {
      if (mounted) setState(() => _bidState = state);
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _controller.loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _stateSub?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bidState = _bidState;
    final authState = ref.watch(authControllerProvider);
    final currentUserId = authState.user?.id;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bid History'),
        actions: [
          if (bidState.totalLoaded > 0)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  '${bidState.totalLoaded} bid${bidState.totalLoaded == 1 ? '' : 's'}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                      ),
                ),
              ),
            ),
        ],
      ),
      body: _buildBody(context, bidState, currentUserId),
    );
  }

  Widget _buildBody(
    BuildContext context,
    BidHistoryState bidState,
    String? currentUserId,
  ) {
    if (bidState.isLoading) {
      return const Center(child: LoadingIndicator());
    }

    if (bidState.error != null && bidState.bids.isEmpty) {
      return CustomErrorWidget(
        message: bidState.error!,
        onRetry: () => _controller.refresh(),
      );
    }

    if (bidState.bids.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.gavel_outlined,
        title: 'No bids yet',
        subtitle: 'Be the first to place a bid on this auction',
      );
    }

    return RefreshIndicator(
      onRefresh: () => _controller.refresh(),
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final bid = bidState.bids[index];
                return BidHistoryItem(
                  bid: bid,
                  rank: index + 1,
                  isCurrentUser: bid.bidderId == currentUserId,
                );
              },
              childCount: bidState.bids.length,
            ),
          ),
          if (bidState.isLoadingMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ),
            ),
          if (bidState.hasReachedEnd && bidState.bids.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'All bids loaded',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey,
                        ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
