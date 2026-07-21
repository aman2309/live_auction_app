import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/firebase_services/server_time_service.dart';
import '../../../core/di/di_container.dart';

enum _TimerPhase { waiting, running, ended }

class SyncedCountdownTimer extends StatefulWidget {
  final DateTime? endTime;
  final VoidCallback? onComplete;
  final bool compact;
  final TextStyle? textStyle;
  final Widget Function(Duration remaining)? builder;

  const SyncedCountdownTimer({
    super.key,
    this.endTime,
    this.onComplete,
    this.compact = true,
    this.textStyle,
    this.builder,
  });

  @override
  State<SyncedCountdownTimer> createState() => _SyncedCountdownTimerState();
}

class _SyncedCountdownTimerState extends State<SyncedCountdownTimer>
    with WidgetsBindingObserver {
  Timer? _timer;
  Duration _remaining = Duration.zero;
  _TimerPhase _phase = _TimerPhase.waiting;
  late final ServerTimeService _serverTime;

  @override
  void initState() {
    super.initState();
    _serverTime = sl<ServerTimeService>();
    WidgetsBinding.instance.addObserver(this);
    _start();
  }

  @override
  void didUpdateWidget(SyncedCountdownTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.endTime != widget.endTime) {
      _cancelTimer();
      _start();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cancelTimer();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _calibrateAndTick();
    }
  }

  Future<void> _calibrateAndTick() async {
    await _serverTime.calibrate();
    _tick();
  }

  void _start() {
    _phase = _TimerPhase.waiting;
    _calibrateAndTick();
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _tick() {
    _cancelTimer();
    _computeRemaining();
    if (_phase == _TimerPhase.ended) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _computeRemaining() {
    if (widget.endTime == null) {
      setState(() {
        _remaining = Duration.zero;
        _phase = _TimerPhase.waiting;
      });
      return;
    }

    final now = _serverTime.serverNow;
    final diff = widget.endTime!.difference(now);

    if (diff.isNegative) {
      if (_phase != _TimerPhase.ended) {
        _cancelTimer();
        setState(() {
          _remaining = Duration.zero;
          _phase = _TimerPhase.ended;
        });
        widget.onComplete?.call();
      }
      return;
    }

    setState(() {
      _remaining = diff;
      _phase = _TimerPhase.running;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_phase == _TimerPhase.waiting) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
              strokeWidth: 1.5,
              color: Colors.orange[300],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            'Syncing...',
            style: widget.textStyle ??
                Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.orange[300],
                    ),
          ),
        ],
      );
    }

    if (_phase == _TimerPhase.ended) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer_off, size: 16, color: Colors.grey),
          const SizedBox(width: 4),
          Text(
            'Ended',
            style: widget.textStyle ??
                Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey,
                      fontWeight: FontWeight.w600,
                    ),
          ),
        ],
      );
    }

    if (widget.builder != null) return widget.builder!(_remaining);

    return widget.compact
        ? _buildCompact(context)
        : _buildFull(context);
  }

  Widget _buildCompact(BuildContext context) {
    final isUrgent = _remaining.inMinutes < 5;
    final color = isUrgent ? Colors.red : Colors.orange;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.timer_outlined, size: 16, color: color),
        const SizedBox(width: 4),
        Text(
          _formatCompact(_remaining),
          style: widget.textStyle ??
              Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
        ),
      ],
    );
  }

  Widget _buildFull(BuildContext context) {
    final isUrgent = _remaining.inMinutes < 5;
    final color = isUrgent ? Colors.red : Colors.orange;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer_outlined, size: 18, color: color),
          const SizedBox(width: 8),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _formatFull(_remaining),
                style: widget.textStyle ??
                    Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
              ),
              Text(
                isUrgent ? 'Ending soon!' : 'Time remaining',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: color.withValues(alpha: 0.7),
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _formatCompact(Duration d) {
    final days = d.inDays;
    final hours = d.inHours.remainder(24);
    final minutes = d.inMinutes.remainder(60);
    final seconds = d.inSeconds.remainder(60);

    if (days > 0) return '${days}d ${hours}h';
    if (hours > 0) return '${hours}h ${minutes}m';
    if (minutes > 0) return '${minutes}m ${seconds}s';
    return '${seconds}s';
  }

  static String _formatFull(Duration d) {
    final days = d.inDays;
    final hours = d.inHours.remainder(24);
    final minutes = d.inMinutes.remainder(60);
    final seconds = d.inSeconds.remainder(60);

    final parts = <String>[];
    if (days > 0) parts.add('${days}d');
    if (hours > 0) parts.add('${hours}h');
    parts.add('${minutes}m');
    parts.add('${seconds}s');
    return parts.join(' ');
  }
}
