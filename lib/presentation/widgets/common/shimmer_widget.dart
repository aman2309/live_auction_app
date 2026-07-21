import 'package:flutter/material.dart';

class AuctionShimmer extends StatelessWidget {
  final bool isGrid;

  const AuctionShimmer({super.key, this.isGrid = true});

  @override
  Widget build(BuildContext context) {
    if (isGrid) return _buildGridShimmer();
    return _buildListShimmer();
  }

  Widget _buildGridShimmer() {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.72,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: 6,
      itemBuilder: (_, __) => _shimmerCard(),
    );
  }

  Widget _buildListShimmer() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _shimmerListTile(),
      ),
    );
  }

  Widget _shimmerCard() {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _shimmerBox(height: 140, width: double.infinity),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _shimmerBox(height: 14, width: 120),
                const SizedBox(height: 8),
                _shimmerBox(height: 18, width: 80),
                const SizedBox(height: 8),
                _shimmerBox(height: 12, width: 60),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _shimmerListTile() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            _shimmerBox(height: 80, width: 80, radius: 8),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _shimmerBox(height: 14, width: 150),
                  const SizedBox(height: 8),
                  _shimmerBox(height: 18, width: 100),
                  const SizedBox(height: 8),
                  _shimmerBox(height: 12, width: 80),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _shimmerBox({
    required double height,
    required double width,
    double radius = 4,
  }) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
