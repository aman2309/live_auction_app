import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/winner_entity.dart';
import '../../domain/usecases/winner/stream_winner_by_auction_usecase.dart';
import '../../core/di/di_container.dart';

final winnerStreamProvider =
    StreamProvider.family<WinnerEntity?, String>((ref, auctionId) {
  final useCase = sl<StreamWinnerByAuctionUseCase>();
  return useCase(auctionId);
});
