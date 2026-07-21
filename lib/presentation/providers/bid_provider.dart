import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/bid_entity.dart';
import '../controllers/bid_controller.dart';
import '../../core/di/di_container.dart';
import '../../domain/usecases/bid/get_paginated_bids_usecase.dart';
import '../../domain/usecases/bid/stream_bids_usecase.dart';

final bidControllerProvider =
    StateNotifierProvider<BidController, BidListState>((ref) {
  throw UnimplementedError('Override in di_container');
});

final getPaginatedBidsUseCaseProvider = Provider<GetPaginatedBidsUseCase>((ref) {
  return sl<GetPaginatedBidsUseCase>();
});

final streamBidsUseCaseProvider = Provider<StreamBidsUseCase>((ref) {
  return sl<StreamBidsUseCase>();
});
