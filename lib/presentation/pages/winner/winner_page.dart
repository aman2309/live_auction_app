import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../config/routes/route_names.dart';
import '../../../domain/entities/winner_entity.dart';
import '../../providers/winner_provider.dart';
import '../../widgets/common/avatar_widget.dart';
import '../../../core/extensions/num_extensions.dart' show NumExtensions;

class WinnerPage extends ConsumerWidget {
  final String auctionId;

  const WinnerPage({super.key, required this.auctionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final winnerAsync = ref.watch(winnerStreamProvider(auctionId));
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Auction Result'),
        actions: [
          IconButton(
            icon: const Icon(Icons.home_rounded),
            onPressed: () => context.go(RouteNames.home),
          ),
        ],
      ),
      body: winnerAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 12),
              Text(
                'Failed to load winner info',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => ref.invalidate(winnerStreamProvider(auctionId)),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (winner) {
          if (winner == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.gavel_rounded, size: 64, color: colorScheme.outline),
                  const SizedBox(height: 16),
                  Text(
                    'No winner yet',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'This auction has no confirmed winner.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.tonal(
                    onPressed: () => context.go(RouteNames.home),
                    child: const Text('Browse Auctions'),
                  ),
                ],
              ),
            );
          }
          return _WinnerContent(winner: winner);
        },
      ),
    );
  }
}

class _WinnerContent extends StatelessWidget {
  final WinnerEntity winner;

  const _WinnerContent({required this.winner});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 16),
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: winner.isConfirmed
                  ? LinearGradient(
                      colors: [colorScheme.primary, colorScheme.tertiary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : winner.isDisputed
                      ? LinearGradient(
                          colors: [colorScheme.error, colorScheme.errorContainer],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
              color: winner.isPending ? colorScheme.primaryContainer : null,
            ),
            child: Icon(
              winner.isConfirmed
                  ? Icons.emoji_events_rounded
                  : winner.isDisputed
                      ? Icons.priority_high_rounded
                      : Icons.hourglass_top_rounded,
              size: 48,
              color: winner.isConfirmed
                  ? colorScheme.onPrimary
                  : winner.isDisputed
                      ? colorScheme.onError
                      : colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            _statusTitle(),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: _statusColor(colorScheme).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _statusIcon(),
                  size: 16,
                  color: _statusColor(colorScheme),
                ),
                const SizedBox(width: 6),
                Text(
                  _statusLabel(),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: _statusColor(colorScheme),
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          _GlassInfoCard(
            colorScheme: colorScheme,
            child: Column(
              children: [
                _WinnerInfoRow(
                  label: 'Auction',
                  value: winner.auctionTitle,
                  icon: Icons.gavel_rounded,
                  colorScheme: colorScheme,
                ),
                const Divider(height: 24),
                _WinnerInfoRow(
                  label: 'Winner',
                  value: winner.winnerName,
                  icon: Icons.person_rounded,
                  colorScheme: colorScheme,
                  trailing: AvatarWidget(
                    name: winner.winnerName,
                    photoURL: winner.winnerPhotoURL,
                    radius: 16,
                  ),
                ),
                const Divider(height: 24),
                _WinnerInfoRow(
                  label: 'Winning Bid',
                  value: winner.winningAmount.toCurrencyString,
                  icon: Icons.attach_money_rounded,
                  colorScheme: colorScheme,
                  valueStyle: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => context.go(RouteNames.home),
              icon: const Icon(Icons.home_rounded),
              label: const Text('Back to Home'),
            ),
          ),
        ],
      ),
    );
  }

  String _statusTitle() {
    if (winner.isConfirmed) return 'Congratulations!';
    if (winner.isDisputed) return 'Under Review';
    return 'Winner Pending';
  }

  String _statusLabel() {
    if (winner.isConfirmed) return 'Confirmed';
    if (winner.isDisputed) return 'Disputed';
    return 'Pending Confirmation';
  }

  IconData _statusIcon() {
    if (winner.isConfirmed) return Icons.check_circle_rounded;
    if (winner.isDisputed) return Icons.warning_amber_rounded;
    return Icons.schedule_rounded;
  }

  Color _statusColor(ColorScheme cs) {
    if (winner.isConfirmed) return cs.primary;
    if (winner.isDisputed) return cs.error;
    return cs.tertiary;
  }
}

class _GlassInfoCard extends StatelessWidget {
  final Widget child;
  final ColorScheme colorScheme;

  const _GlassInfoCard({
    required this.child,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: child,
    );
  }
}

class _WinnerInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final ColorScheme colorScheme;
  final Widget? trailing;
  final TextStyle? valueStyle;

  const _WinnerInfoRow({
    required this.label,
    required this.value,
    required this.icon,
    required this.colorScheme,
    this.trailing,
    this.valueStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: valueStyle ??
                    Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          trailing!,
        ],
      ],
    );
  }
}
