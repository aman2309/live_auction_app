import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/bid_entity.dart';
import '../../domain/usecases/bid/get_bids_usecase.dart';
import '../../domain/usecases/bid/place_bid_usecase.dart';
import '../../domain/usecases/bid/stream_bids_usecase.dart';
import '../../core/firebase_services/analytics_service.dart';

class BidListState {
  final List<BidEntity> bids;
  final bool isLoading;
  final bool isPlacingBid;
  final String? error;
  final String? bidSuccess;
  final bool canRetry;

  const BidListState({
    this.bids = const [],
    this.isLoading = true,
    this.isPlacingBid = false,
    this.error,
    this.bidSuccess,
    this.canRetry = false,
  });

  BidEntity? get highestBid =>
      bids.isEmpty ? null : bids.reduce((a, b) => a.amount > b.amount ? a : b);

  BidListState copyWith({
    List<BidEntity>? bids,
    bool? isLoading,
    bool? isPlacingBid,
    String? error,
    String? bidSuccess,
    bool? canRetry,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return BidListState(
      bids: bids ?? this.bids,
      isLoading: isLoading ?? this.isLoading,
      isPlacingBid: isPlacingBid ?? this.isPlacingBid,
      error: clearError ? null : (error ?? this.error),
      bidSuccess: clearSuccess ? null : (bidSuccess ?? this.bidSuccess),
      canRetry: canRetry ?? this.canRetry,
    );
  }
}

class BidController extends StateNotifier<BidListState> {
  final GetBidsUseCase _getBidsUseCase;
  final PlaceBidUseCase _placeBidUseCase;
  final StreamBidsUseCase _streamBidsUseCase;
  final AnalyticsService _analyticsService;
  StreamSubscription<List<BidEntity>>? _streamSubscription;

  BidController({
    required GetBidsUseCase getBidsUseCase,
    required PlaceBidUseCase placeBidUseCase,
    required StreamBidsUseCase streamBidsUseCase,
    required AnalyticsService analyticsService,
  })  : _getBidsUseCase = getBidsUseCase,
        _placeBidUseCase = placeBidUseCase,
        _streamBidsUseCase = streamBidsUseCase,
        _analyticsService = analyticsService,
        super(const BidListState());

  void streamBids(String auctionId) {
    _streamSubscription?.cancel();
    _streamSubscription = _streamBidsUseCase(auctionId).listen((bids) {
      state = state.copyWith(bids: bids, clearError: true);
    });
  }

  Future<void> loadBids(String auctionId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _getBidsUseCase(GetBidsParams(auctionId: auctionId));
    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        error: failure.message,
      ),
      (bids) => state = state.copyWith(
        bids: bids,
        isLoading: false,
      ),
    );
  }

  Future<void> placeBid({
    required String auctionId,
    required String bidderId,
    required String? bidderName,
    required String? bidderPhotoURL,
    required double amount,
  }) async {
    state = state.copyWith(
      isPlacingBid: true,
      clearError: true,
      clearSuccess: true,
      canRetry: false,
    );

    final result = await _placeBidUseCase(
      PlaceBidParams(
        auctionId: auctionId,
        bidderId: bidderId,
        bidderName: bidderName,
        bidderPhotoURL: bidderPhotoURL,
        amount: amount,
      ),
    );

    result.fold(
      (failure) {
        final isContention =
            failure.message.contains('Someone placed a higher bid');
        state = state.copyWith(
          isPlacingBid: false,
          error: failure.message,
          canRetry: isContention,
        );
      },
      (bid) {
        _analyticsService.logBidPlaced(auctionId: auctionId, amount: amount);
        state = state.copyWith(
          isPlacingBid: false,
          bidSuccess: 'Bid placed successfully',
          canRetry: false,
        );
      },
    );
  }
}
