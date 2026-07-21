import 'package:flutter/material.dart';
import '../common/synced_countdown_timer.dart';

class AuctionTimer extends StatelessWidget {
  final DateTime? endTime;
  final VoidCallback? onComplete;
  final bool compact;

  const AuctionTimer({
    super.key,
    this.endTime,
    this.onComplete,
    this.compact = true,
  });

  @override
  Widget build(BuildContext context) {
    return SyncedCountdownTimer(
      endTime: endTime,
      onComplete: onComplete,
      compact: compact,
    );
  }
}
