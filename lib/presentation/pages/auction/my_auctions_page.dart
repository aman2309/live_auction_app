import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../config/routes/route_names.dart';
import '../../providers/auction_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/auction/auction_card.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/error_widget.dart';

class MyAuctionsPage extends ConsumerWidget {
  const MyAuctionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auctionState = ref.watch(auctionControllerProvider);
    final authState = ref.watch(authControllerProvider);
    final userId = authState.user?.id ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('My Auctions')),
      body: () {
        if (auctionState.isLoading) {
          return const Center(child: LoadingIndicator());
        }
        if (auctionState.error != null && auctionState.auctions.isEmpty) {
          return CustomErrorWidget(
            message: auctionState.error!,
            onRetry: () =>
                ref.read(auctionControllerProvider.notifier).refresh(),
          );
        }

        final myAuctions =
            auctionState.auctions.where((a) => a.sellerId == userId).toList();

        if (myAuctions.isEmpty) {
          return EmptyStateWidget(
            icon: Icons.gavel,
            title: 'No auctions yet',
            subtitle: 'Create your first auction to get started',
            action: ElevatedButton.icon(
              onPressed: () => context.push(RouteNames.createAuction),
              icon: const Icon(Icons.add),
              label: const Text('Create Auction'),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async =>
              ref.read(auctionControllerProvider.notifier).refresh(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: myAuctions.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AuctionCard(auction: myAuctions[index]),
              );
            },
          ),
        );
      }(),
    );
  }
}
