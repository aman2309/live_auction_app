import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/entities/auction_entity.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/extensions/num_extensions.dart';
import '../../../core/errors/error_handler.dart';
import '../../providers/bid_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/auction_provider.dart';
import '../common/error_snackbar.dart';

class BidInput extends ConsumerStatefulWidget {
  final String auctionId;

  const BidInput({super.key, required this.auctionId});

  @override
  ConsumerState<BidInput> createState() => _BidInputState();
}

class _BidInputState extends ConsumerState<BidInput> {
  final _formKey = GlobalKey<FormState>();
  final _bidController = TextEditingController();
  String? _fieldError;

  AuctionEntity? _auction;
  StreamSubscription<AuctionEntity?>? _auctionSub;

  AuctionEntity? get auction => _auction;
  double get minimumBid =>
      (_auction?.currentPrice ?? 0) + (_auction?.minimumIncrement ?? 1.0);

  bool get isSeller {
    final user = ref.read(authControllerProvider).user;
    return user?.id == _auction?.sellerId;
  }

  @override
  void initState() {
    super.initState();
    _bidController.addListener(_validateField);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _subscribeToAuction();
    });
  }

  void _subscribeToAuction() {
    _auctionSub = ref.read(auctionDetailsStreamProvider(widget.auctionId).stream).listen((auction) {
      if (!mounted) return;
      final previous = _auction;
      setState(() => _auction = auction);
      if (previous == null || previous.currentPrice != auction.currentPrice) {
        final newMin = minimumBid;
        final current = double.tryParse(_bidController.text) ?? 0;
        if (current < newMin) {
          _bidController.text = newMin.toStringAsFixed(2);
        }
      }
    });
  }

  @override
  void dispose() {
    _auctionSub?.cancel();
    _bidController.removeListener(_validateField);
    _bidController.dispose();
    super.dispose();
  }

  void _validateField() {
    final value = _bidController.text;
    final amount = double.tryParse(value);
    if (amount == null || amount < minimumBid) {
      setState(() => _fieldError = 'Min bid is ${minimumBid.toCurrencyString}');
    } else {
      setState(() => _fieldError = null);
    }
  }

  void _increment(double delta) {
    final current = double.tryParse(_bidController.text) ?? minimumBid;
    final next = current + delta;
    if (next >= minimumBid) {
      _bidController.text = next.toStringAsFixed(2);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.tryParse(_bidController.text.trim());
    if (amount == null || amount < minimumBid) return;

    final user = ref.read(authControllerProvider).user;
    if (user == null) return;

    await ref.read(bidControllerProvider.notifier).placeBid(
          auctionId: widget.auctionId,
          bidderId: user.id,
          bidderName: user.displayName,
          bidderPhotoURL: user.photoURL,
          amount: amount,
        );

    final bidState = ref.read(bidControllerProvider);
    if (bidState.bidSuccess != null && mounted) {
      Navigator.pop(context);
      ErrorSnackBar.showSimple(
        context,
        message: 'Bid placed: ${amount.toCurrencyString}',
        isError: false,
      );
    }
    if (bidState.error != null && mounted) {
      final error = AppError(
        title: bidState.canRetry ? 'Bid Contention' : 'Bid Failed',
        message: bidState.error!,
        category: bidState.canRetry ? ErrorCategory.firebase : ErrorCategory.unknown,
        canRetry: bidState.canRetry,
      );
      ErrorSnackBar.show(
        context,
        error: error,
        onRetry: bidState.canRetry ? _submit : null,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bidState = ref.watch(bidControllerProvider);
    final isPlacing = bidState.isPlacingBid;
    final currentAuction = _auction;

    if (currentAuction == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (isSeller) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.info_outline, color: Colors.orange[700], size: 32),
            const SizedBox(height: 12),
            Text(
              'You cannot bid on your own auction',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }

    if (!currentAuction.isActive) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.gavel, size: 32, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              'This auction is no longer active',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }

    final currentMinBid = currentAuction.currentPrice +
        currentAuction.minimumIncrement;

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Place Your Bid',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              context,
              'Current bid',
              currentAuction.currentPrice.toCurrencyString,
            ),
            _buildInfoRow(
              context,
              'Min increment',
              currentAuction.minimumIncrement.toCurrencyString,
            ),
            _buildInfoRow(
              context,
              'You must bid at least',
              currentMinBid.toCurrencyString,
              highlight: true,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildStepButton(
                  context,
                  icon: Icons.remove,
                  delta: -currentAuction.minimumIncrement,
                  enabled: !isPlacing,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _bidController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d+\.?\d{0,2}'),
                      ),
                    ],
                    enabled: !isPlacing,
                    decoration: InputDecoration(
                      labelText: 'Bid Amount',
                      prefixText: '\$ ',
                      prefixIcon: const Icon(Icons.attach_money),
                      errorText: _fieldError,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Amount is required';
                      }
                      final amount = double.tryParse(value);
                      if (amount == null) return 'Invalid amount';
                      if (amount < currentMinBid) {
                        return 'Min bid is ${currentMinBid.toCurrencyString}';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 8),
                _buildStepButton(
                  context,
                  icon: Icons.add,
                  delta: currentAuction.minimumIncrement,
                  enabled: !isPlacing,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                _buildQuickBidChip(
                  context,
                  label: '+${currentAuction.minimumIncrement.toCurrencyString}',
                  amount: currentMinBid,
                ),
                _buildQuickBidChip(
                  context,
                  label:
                      '+${(currentAuction.minimumIncrement * 2).toCurrencyString}',
                  amount: currentMinBid + currentAuction.minimumIncrement,
                ),
                _buildQuickBidChip(
                  context,
                  label:
                      '+${(currentAuction.minimumIncrement * 5).toCurrencyString}',
                  amount: currentMinBid + (currentAuction.minimumIncrement * 4),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: isPlacing ? null : _submit,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
              ),
              child: isPlacing
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      'Place Bid - ${currentMinBid.toCurrencyString}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    String label,
    String value, {
    bool highlight = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: highlight ? FontWeight.bold : FontWeight.w500,
                  color: highlight
                      ? Theme.of(context).colorScheme.primary
                      : null,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepButton(
    BuildContext context, {
    required IconData icon,
    required double delta,
    required bool enabled,
  }) {
    return SizedBox(
      width: 44,
      height: 44,
      child: OutlinedButton(
        onPressed: enabled ? () => _increment(delta) : null,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Icon(icon, size: 20),
      ),
    );
  }

  Widget _buildQuickBidChip(
    BuildContext context, {
    required String label,
    required double amount,
  }) {
    return ActionChip(
      label: Text(label),
      onPressed: () => _bidController.text = amount.toStringAsFixed(2),
    );
  }
}
