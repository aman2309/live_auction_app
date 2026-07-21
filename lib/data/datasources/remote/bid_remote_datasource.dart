import '../../models/bid_model.dart';
import '../../../domain/entities/paginated_bids_result.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

abstract class BidRemoteDataSource {
  Future<List<BidModel>> getBidsByAuction(String auctionId);
  Future<PaginatedBidsResult> getBidsByAuctionPaginated({
    required String auctionId,
    int pageSize = 20,
    DocumentSnapshot? startAfter,
  });
  Future<BidModel> placeBidTransaction({
    required String auctionId,
    required String bidderId,
    required String? bidderName,
    required String? bidderPhotoURL,
    required double amount,
  });
  Future<BidModel?> getHighestBid(String auctionId);
  Stream<List<BidModel>> streamBidsByAuction(String auctionId);
  Future<List<BidModel>> getBidsByUser(String userId);
}
