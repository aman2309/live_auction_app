import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/bid_entity.dart';
import '../../domain/entities/paginated_bids_result.dart';
import '../../domain/usecases/bid/get_paginated_bids_usecase.dart';
import '../../domain/usecases/bid/stream_bids_usecase.dart';
import '../../core/constants/app_constants.dart';

class BidHistoryState {
  final List<BidEntity> bids;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasReachedEnd;
  final String? error;
  final int totalLoaded;

  const BidHistoryState({
    this.bids = const [],
    this.isLoading = true,
    this.isLoadingMore = false,
    this.hasReachedEnd = false,
    this.error,
    this.totalLoaded = 0,
  });

  BidHistoryState copyWith({
    List<BidEntity>? bids,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasReachedEnd,
    String? error,
    int? totalLoaded,
    bool clearError = false,
  }) {
    return BidHistoryState(
      bids: bids ?? this.bids,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasReachedEnd: hasReachedEnd ?? this.hasReachedEnd,
      error: clearError ? null : (error ?? this.error),
      totalLoaded: totalLoaded ?? this.totalLoaded,
    );
  }
}

class BidHistoryController extends StateNotifier<BidHistoryState> {
  final GetPaginatedBidsUseCase _getPaginatedBidsUseCase;
  final StreamBidsUseCase _streamBidsUseCase;
  final String auctionId;
  final int pageSize;

  DocumentSnapshot? _cursor;
  StreamSubscription<List<BidEntity>>? _streamSubscription;

  BidHistoryController({
    required GetPaginatedBidsUseCase getPaginatedBidsUseCase,
    required StreamBidsUseCase streamBidsUseCase,
    required this.auctionId,
    this.pageSize = AppConstants.paginationLimit,
  })  : _getPaginatedBidsUseCase = getPaginatedBidsUseCase,
        _streamBidsUseCase = streamBidsUseCase,
        super(const BidHistoryState()) {
    _loadInitial();
    _subscribeToStream();
  }

  Future<void> _loadInitial() async {
    state = state.copyWith(isLoading: true, clearError: true);

    final result = await _getPaginatedBidsUseCase(
      GetPaginatedBidsParams(
        auctionId: auctionId,
        pageSize: pageSize,
      ),
    );

    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        error: failure.message,
      ),
      (paginated) {
        _cursor = paginated.lastDocument;
        state = state.copyWith(
          bids: paginated.bids,
          isLoading: false,
          hasReachedEnd: paginated.hasReachedEnd,
          totalLoaded: paginated.bids.length,
        );
      },
    );
  }

  void _subscribeToStream() {
    _streamSubscription?.cancel();
    _streamSubscription = _streamBidsUseCase(auctionId).listen((newBids) {
      if (newBids.isEmpty) return;

      final existingIds = state.bids.map((b) => b.id).toSet();
      final trulyNew =
          newBids.where((b) => !existingIds.contains(b.id)).toList();

      if (trulyNew.isEmpty) return;

      final merged = <BidEntity>[...trulyNew, ...state.bids];
      merged.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      state = state.copyWith(
        bids: merged,
        totalLoaded: merged.length,
      );
    });
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || state.hasReachedEnd) return;

    state = state.copyWith(isLoadingMore: true);

    final result = await _getPaginatedBidsUseCase(
      GetPaginatedBidsParams(
        auctionId: auctionId,
        pageSize: pageSize,
        startAfter: _cursor,
      ),
    );

    result.fold(
      (failure) => state = state.copyWith(
        isLoadingMore: false,
        error: failure.message,
      ),
      (paginated) {
        _cursor = paginated.lastDocument;
        final merged = <BidEntity>[...state.bids, ...paginated.bids];
        merged.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        state = state.copyWith(
          bids: merged,
          isLoadingMore: false,
          hasReachedEnd: paginated.hasReachedEnd,
          totalLoaded: merged.length,
        );
      },
    );
  }

  Future<void> refresh() async {
    _cursor = null;
    state = state.copyWith(bids: [], isLoading: true, hasReachedEnd: false);
    await _loadInitial();
  }

  @override
  void dispose() {
    _streamSubscription?.cancel();
    super.dispose();
  }
}
