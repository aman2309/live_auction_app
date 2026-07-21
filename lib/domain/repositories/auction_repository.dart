import 'package:dartz/dartz.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../entities/auction_entity.dart';
import '../entities/paginated_auctions_result.dart';
import '../../core/errors/failures/failure.dart';

abstract class AuctionRepository {
  Future<Either<Failure, PaginatedAuctionsResult>> getAuctions({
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
  Future<Either<Failure, AuctionEntity>> getAuctionById(String id);
  Future<Either<Failure, AuctionEntity>> createAuction(AuctionEntity auction);
  Future<Either<Failure, void>> updateAuction(AuctionEntity auction);
  Future<Either<Failure, void>> deleteAuction(String id);
  Stream<List<AuctionEntity>> streamAuctions({
    String? status,
    String? category,
    double? minPrice,
    double? maxPrice,
    String? orderBy,
    bool descending,
    int? limit,
  });
  Stream<AuctionEntity> streamAuction(String id);
}
