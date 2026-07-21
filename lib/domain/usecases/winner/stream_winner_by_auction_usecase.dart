import '../../entities/winner_entity.dart';
import '../../repositories/winner_repository.dart';

class StreamWinnerByAuctionUseCase {
  final WinnerRepository repository;

  StreamWinnerByAuctionUseCase(this.repository);

  Stream<WinnerEntity?> call(String auctionId) {
    return repository.streamWinnerByAuction(auctionId);
  }
}
