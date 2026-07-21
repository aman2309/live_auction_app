import 'package:dartz/dartz.dart';
import '../entities/bid_entity.dart';
import '../entities/paginated_bids_result.dart';
import '../../core/errors/failures/failure.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

abstract class BidRepository {
  Future<Either<Failure, List<BidEntity>>> getBidsByAuction(String auctionId);
  Future<Either<Failure, PaginatedBidsResult>> getBidsByAuctionPaginated({
    required String auctionId,
    int pageSize = 20,
    DocumentSnapshot? startAfter,
  });
  Future<Either<Failure, BidEntity>> placeBid({
    required String auctionId,
    required String bidderId,
    required String? bidderName,
    required String? bidderPhotoURL,
    required double amount,
  });
  Future<Either<Failure, BidEntity?>> getHighestBid(String auctionId);
  Stream<List<BidEntity>> streamBidsByAuction(String auctionId);
  Future<Either<Failure, List<BidEntity>>> getBidsByUser(String userId);
}
