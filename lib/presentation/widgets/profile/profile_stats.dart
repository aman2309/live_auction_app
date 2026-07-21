import 'package:flutter/material.dart';

class ProfileStats extends StatelessWidget {
  final int totalAuctions;
  final int totalBids;
  final int totalWins;
  final double rating;

  const ProfileStats({
    super.key,
    required this.totalAuctions,
    required this.totalBids,
    required this.totalWins,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStat(context, 'Auctions', totalAuctions.toString()),
            _buildDivider(),
            _buildStat(context, 'Bids', totalBids.toString()),
            _buildDivider(),
            _buildStat(context, 'Wins', totalWins.toString()),
            _buildDivider(),
            _buildStat(context, 'Rating', rating.toStringAsFixed(1)),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey,
              ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 40,
      width: 1,
      color: Colors.grey[300],
    );
  }
}
