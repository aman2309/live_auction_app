import 'package:flutter/material.dart';
import '../../../domain/entities/bid_entity.dart';
import 'bid_card.dart';

class BidHistoryList extends StatelessWidget {
  final List<BidEntity> bids;

  const BidHistoryList({super.key, required this.bids});

  @override
  Widget build(BuildContext context) {
    if (bids.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('No bids yet. Be the first to bid!'),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: bids.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: BidCard(bid: bids[index]),
        );
      },
    );
  }
}
