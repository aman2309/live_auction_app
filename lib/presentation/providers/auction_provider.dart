import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/di_container.dart';
import '../../core/services/auction_status_service.dart';
import '../../domain/entities/auction_entity.dart';
import '../controllers/auction_controller.dart';

final auctionControllerProvider =
    StateNotifierProvider<AuctionController, AuctionListState>((ref) {
  throw UnimplementedError('Override in di_container');
});

final auctionDetailsStreamProvider =
    StreamProvider.family<AuctionEntity, String>((ref, auctionId) {
  final controller = ref.read(auctionControllerProvider.notifier);
  return controller.streamAuction(auctionId);
});

final auctionViewModeProvider =
    StateProvider<AuctionViewMode>((ref) => AuctionViewMode.grid);

final auctionStatusServiceProvider = Provider<AuctionStatusService>((ref) {
  return sl<AuctionStatusService>();
});

final activeAuctionsStreamProvider =
    StreamProvider<List<AuctionEntity>>((ref) {
  return ref.watch(auctionStatusServiceProvider).streamActiveAuctions();
});

final endingSoonAuctionsStreamProvider =
    StreamProvider<List<AuctionEntity>>((ref) {
  return ref
      .watch(auctionStatusServiceProvider)
      .streamEndingSoonAuctions(withinMinutes: 15);
});

final pendingAuctionsStreamProvider =
    StreamProvider<List<AuctionEntity>>((ref) {
  return ref.watch(auctionStatusServiceProvider).streamPendingAuctions();
});

final endedAuctionsStreamProvider =
    StreamProvider<List<AuctionEntity>>((ref) {
  return ref.watch(auctionStatusServiceProvider).streamEndedAuctions();
});

final completedAuctionsStreamProvider =
    StreamProvider<List<AuctionEntity>>((ref) {
  return ref.watch(auctionStatusServiceProvider).streamCompletedAuctions();
});

final auctionCountByStatusProvider =
    StreamProvider.family<int, AuctionStatus>((ref, status) {
  return ref.watch(auctionStatusServiceProvider).streamCountByStatus(status);
});
