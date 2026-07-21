import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/auction_model.dart';
import 'package:live_auction/domain/entities/paginated_auctions_result.dart';

abstract class AuctionRemoteDataSource {
  Future<PaginatedAuctionsResult> getAuctions({
    String? status,
    int? limit,
    String? orderBy,
    bool descending = true,
    DocumentSnapshot? startAfter,
    String? titleQuery,
    String? category,
    double? minPrice,
    double? maxPrice,
  });
  Future<AuctionModel> getAuctionById(String id);
  Future<AuctionModel> createAuction(AuctionModel auction);
  Future<void> updateAuction(AuctionModel auction);
  Future<void> deleteAuction(String id);
  Future<List<AuctionModel>> getAuctionsBySeller(String sellerId);
  Stream<List<AuctionModel>> streamAuctions({
    String? status,
    String? category,
    double? minPrice,
    double? maxPrice,
    String? orderBy,
    bool descending = true,
    int? limit,
  });
  Stream<AuctionModel> streamAuction(String id);
}
