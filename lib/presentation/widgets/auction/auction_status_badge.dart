import 'package:flutter/material.dart';
import '../../../domain/entities/auction_entity.dart';
import '../../../core/services/auction_status_service_impl.dart';

class AuctionStatusBadge extends StatelessWidget {
  final AuctionStatus status;

  const AuctionStatusBadge({super.key, required this.status});

  static const Map<AuctionStatus, _StatusStyle> _styles = {
    AuctionStatus.pending: _StatusStyle(
      color: Colors.white,
      background: Color(0xFFF57C00),
      label: 'Upcoming',
    ),
    AuctionStatus.active: _StatusStyle(
      color: Colors.white,
      background: Color(0xFF2E7D32),
      label: 'Live',
    ),
    AuctionStatus.ended: _StatusStyle(
      color: Colors.white,
      background: Color(0xFF616161),
      label: 'Ended',
    ),
    AuctionStatus.completed: _StatusStyle(
      color: Colors.white,
      background: Color(0xFF1565C0),
      label: 'Completed',
    ),
    AuctionStatus.cancelled: _StatusStyle(
      color: Colors.white,
      background: Color(0xFFC62828),
      label: 'Cancelled',
    ),
  };

  @override
  Widget build(BuildContext context) {
    final style = _styles[status] ?? _styles[AuctionStatus.pending]!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        style.label,
        style: TextStyle(
          color: style.color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _StatusStyle {
  final Color color;
  final Color background;
  final String label;

  const _StatusStyle({
    required this.color,
    required this.background,
    required this.label,
  });
}
