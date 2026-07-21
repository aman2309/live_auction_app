import '../../entities/bid_entity.dart';
import '../../repositories/bid_repository.dart';

class StreamBidsUseCase {
  final BidRepository repository;

  StreamBidsUseCase(this.repository);

  Stream<List<BidEntity>> call(String auctionId) {
    return repository.streamBidsByAuction(auctionId);
  }
}
