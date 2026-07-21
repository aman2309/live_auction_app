import '../../entities/auction_entity.dart';
import '../../repositories/auction_repository.dart';

class StreamAuctionsUseCase {
  final AuctionRepository repository;

  StreamAuctionsUseCase(this.repository);

  Stream<List<AuctionEntity>> call({
    String? status,
    String? category,
    double? minPrice,
    double? maxPrice,
    String? orderBy,
    bool descending = true,
    int? limit,
  }) {
    return repository.streamAuctions(
      status: status,
      category: category,
      minPrice: minPrice,
      maxPrice: maxPrice,
      orderBy: orderBy,
      descending: descending,
      limit: limit,
    );
  }

  Stream<AuctionEntity> streamAuction(String id) {
    return repository.streamAuction(id);
  }
}
