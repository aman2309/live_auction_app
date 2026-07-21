import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/auction_entity.dart';
import '../../domain/usecases/auction/get_auctions_usecase.dart';
import '../../domain/usecases/auction/get_auction_details_usecase.dart';
import '../../domain/usecases/auction/create_auction_usecase.dart';
import '../../domain/usecases/auction/delete_auction_usecase.dart';
import '../../domain/usecases/auction/stream_auctions_usecase.dart';
import '../../core/firebase_services/analytics_service.dart';
import '../../core/constants/firestore_constants.dart';

enum AuctionViewMode { grid, list }

enum AuctionSortOption { newest, oldest, priceHigh, priceLow, endingSoon }

class AuctionListState {
  final List<AuctionEntity> auctions;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasReachedEnd;
  final String? error;
  final DocumentSnapshot? lastDocument;
  final String? statusFilter;
  final String? titleQuery;
  final String? categoryFilter;
  final double? minPrice;
  final double? maxPrice;
  final AuctionSortOption sortOption;

  const AuctionListState({
    this.auctions = const [],
    this.isLoading = true,
    this.isLoadingMore = false,
    this.hasReachedEnd = false,
    this.error,
    this.lastDocument,
    this.statusFilter,
    this.titleQuery,
    this.categoryFilter,
    this.minPrice,
    this.maxPrice,
    this.sortOption = AuctionSortOption.newest,
  });

  AuctionListState copyWith({
    List<AuctionEntity>? auctions,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasReachedEnd,
    String? error,
    DocumentSnapshot? lastDocument,
    String? statusFilter,
    String? titleQuery,
    String? categoryFilter,
    double? minPrice,
    double? maxPrice,
    AuctionSortOption? sortOption,
    bool clearError = false,
    bool clearLastDocument = false,
    bool clearStatusFilter = false,
    bool clearTitleQuery = false,
    bool clearCategoryFilter = false,
    bool clearMinPrice = false,
    bool clearMaxPrice = false,
  }) {
    return AuctionListState(
      auctions: auctions ?? this.auctions,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasReachedEnd: hasReachedEnd ?? this.hasReachedEnd,
      error: clearError ? null : (error ?? this.error),
      lastDocument: clearLastDocument ? null : (lastDocument ?? this.lastDocument),
      statusFilter: clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      titleQuery: clearTitleQuery ? null : (titleQuery ?? this.titleQuery),
      categoryFilter: clearCategoryFilter ? null : (categoryFilter ?? this.categoryFilter),
      minPrice: clearMinPrice ? null : (minPrice ?? this.minPrice),
      maxPrice: clearMaxPrice ? null : (maxPrice ?? this.maxPrice),
      sortOption: sortOption ?? this.sortOption,
    );
  }

  ({String orderBy, bool descending}) get sortParams {
    switch (sortOption) {
      case AuctionSortOption.newest:
        return (orderBy: FirestoreConstants.createdAtField, descending: true);
      case AuctionSortOption.oldest:
        return (orderBy: FirestoreConstants.createdAtField, descending: false);
      case AuctionSortOption.priceHigh:
        return (orderBy: FirestoreConstants.currentPriceField, descending: true);
      case AuctionSortOption.priceLow:
        return (orderBy: FirestoreConstants.currentPriceField, descending: false);
      case AuctionSortOption.endingSoon:
        return (orderBy: FirestoreConstants.endTimeField, descending: false);
    }
  }
}

class AuctionController extends StateNotifier<AuctionListState> {
  final GetAuctionsUseCase _getAuctionsUseCase;
  final GetAuctionDetailsUseCase _getAuctionDetailsUseCase;
  final CreateAuctionUseCase _createAuctionUseCase;
  final DeleteAuctionUseCase _deleteAuctionUseCase;
  final StreamAuctionsUseCase _streamAuctionsUseCase;
  final AnalyticsService _analyticsService;
  StreamSubscription<List<AuctionEntity>>? _streamSubscription;
  static const int _pageSize = 20;

  AuctionController({
    required GetAuctionsUseCase getAuctionsUseCase,
    required GetAuctionDetailsUseCase getAuctionDetailsUseCase,
    required CreateAuctionUseCase createAuctionUseCase,
    required DeleteAuctionUseCase deleteAuctionUseCase,
    required StreamAuctionsUseCase streamAuctionsUseCase,
    required AnalyticsService analyticsService,
  })  : _getAuctionsUseCase = getAuctionsUseCase,
        _getAuctionDetailsUseCase = getAuctionDetailsUseCase,
        _createAuctionUseCase = createAuctionUseCase,
        _deleteAuctionUseCase = deleteAuctionUseCase,
        _streamAuctionsUseCase = streamAuctionsUseCase,
        _analyticsService = analyticsService,
        super(const AuctionListState());

  bool get _hasActiveFilters =>
      state.statusFilter != null ||
      state.categoryFilter != null ||
      state.minPrice != null ||
      state.maxPrice != null;

  Future<void> loadAuctions() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final sortParams = state.sortParams;
    final hasTitle = state.titleQuery != null && state.titleQuery!.isNotEmpty;

    if (_hasActiveFilters || hasTitle) {
      final result = await _getAuctionsUseCase(
        GetAuctionsParams(
          limit: _pageSize,
          status: state.statusFilter,
          orderBy: hasTitle ? null : sortParams.orderBy,
          descending: sortParams.descending,
          titleQuery: state.titleQuery,
          category: state.categoryFilter,
          minPrice: state.minPrice,
          maxPrice: state.maxPrice,
        ),
      );
      result.fold(
        (failure) => state = state.copyWith(
          isLoading: false,
          error: failure.message,
        ),
        (paginated) {
          state = AuctionListState(
            auctions: paginated.auctions,
            isLoading: false,
            hasReachedEnd: paginated.hasReachedEnd,
            lastDocument: paginated.lastDocument,
            statusFilter: state.statusFilter,
            titleQuery: state.titleQuery,
            categoryFilter: state.categoryFilter,
            minPrice: state.minPrice,
            maxPrice: state.maxPrice,
            sortOption: state.sortOption,
          );
        },
      );
    } else {
      _streamSubscription?.cancel();
      _streamSubscription = _streamAuctionsUseCase(
        limit: _pageSize,
        orderBy: sortParams.orderBy,
        descending: sortParams.descending,
      ).listen(
        (auctions) {
          if (mounted) {
            state = state.copyWith(
              auctions: auctions,
              isLoading: false,
              hasReachedEnd: auctions.length < _pageSize,
            );
          }
        },
        onError: (e) {
          if (mounted) {
            state = state.copyWith(isLoading: false, error: e.toString());
          }
        },
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || state.hasReachedEnd || state.lastDocument == null) {
      return;
    }
    state = state.copyWith(isLoadingMore: true);
    final sortParams = state.sortParams;
    final hasTitle = state.titleQuery != null && state.titleQuery!.isNotEmpty;
    final result = await _getAuctionsUseCase(
      GetAuctionsParams(
        limit: _pageSize,
        startAfter: state.lastDocument,
        status: state.statusFilter,
        orderBy: hasTitle ? null : sortParams.orderBy,
        descending: sortParams.descending,
        titleQuery: state.titleQuery,
        category: state.categoryFilter,
        minPrice: state.minPrice,
        maxPrice: state.maxPrice,
      ),
    );
    result.fold(
      (failure) => state = state.copyWith(
        isLoadingMore: false,
        error: failure.message,
      ),
      (paginated) {
        state = state.copyWith(
          auctions: [...state.auctions, ...paginated.auctions],
          isLoadingMore: false,
          hasReachedEnd: paginated.hasReachedEnd,
          lastDocument: paginated.lastDocument,
        );
      },
    );
  }

  void setStatusFilter(String? status) {
    state = state.copyWith(
      statusFilter: status,
      clearLastDocument: true,
    );
    loadAuctions();
  }

  void setCategoryFilter(String? category) {
    state = state.copyWith(
      categoryFilter: category,
      clearLastDocument: true,
    );
    loadAuctions();
  }

  void setPriceRange({double? minPrice, double? maxPrice}) {
    state = state.copyWith(
      minPrice: minPrice,
      maxPrice: maxPrice,
      clearLastDocument: true,
    );
    loadAuctions();
  }

  void clearPriceRange() {
    state = state.copyWith(
      clearMinPrice: true,
      clearMaxPrice: true,
      clearLastDocument: true,
    );
    loadAuctions();
  }

  void setSortOption(AuctionSortOption option) {
    state = state.copyWith(
      sortOption: option,
      clearLastDocument: true,
    );
    loadAuctions();
  }

  void searchByTitle(String? query) {
    final q = (query?.trim().isEmpty ?? true) ? null : query!.trim();
    state = state.copyWith(
      titleQuery: q,
      clearLastDocument: true,
    );
    loadAuctions();
  }

  Future<void> refresh() async {
    await loadAuctions();
  }

  Stream<AuctionEntity> streamAuction(String id) {
    return _streamAuctionsUseCase.streamAuction(id);
  }

  Future<AuctionEntity?> getAuctionById(String id) async {
    final result = await _getAuctionDetailsUseCase(
      AuctionDetailsParams(auctionId: id),
    );
    return result.fold(
      (_) => null,
      (auction) => auction,
    );
  }

  Future<void> createAuction(AuctionEntity auction) async {
    final result =
        await _createAuctionUseCase(CreateAuctionParams(auction: auction));
    result.fold(
      (failure) => throw Exception(failure.message),
      (created) {
        _analyticsService.logAuctionCreated(auctionId: created.id);
        loadAuctions();
      },
    );
  }

  Future<void> deleteAuction(String id) async {
    final result =
        await _deleteAuctionUseCase(DeleteAuctionParams(auctionId: id));
    result.fold(
      (failure) => throw Exception(failure.message),
      (_) => loadAuctions(),
    );
  }

  @override
  void dispose() {
    _streamSubscription?.cancel();
    super.dispose();
  }
}
