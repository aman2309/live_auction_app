import 'package:dartz/dartz.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/bid_entity.dart';
import '../../domain/entities/paginated_bids_result.dart';
import '../../domain/repositories/bid_repository.dart';
import '../datasources/remote/bid_remote_datasource.dart';
import '../../core/errors/failures/failure.dart';
import '../../core/errors/failures/failure_mapper.dart';
import '../../core/network/network_info.dart';

class BidRepositoryImpl implements BidRepository {
  final BidRemoteDataSource bidRemoteDataSource;
  final NetworkInfo networkInfo;

  BidRepositoryImpl({
    required this.bidRemoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<BidEntity>>> getBidsByAuction(
      String auctionId) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final bids = await bidRemoteDataSource.getBidsByAuction(auctionId);
      return Right(bids);
    } catch (e) {
      return Left(FailureMapper.fromException(e as Exception));
    }
  }

  @override
  Future<Either<Failure, PaginatedBidsResult>> getBidsByAuctionPaginated({
    required String auctionId,
    int pageSize = 20,
    DocumentSnapshot? startAfter,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final result = await bidRemoteDataSource.getBidsByAuctionPaginated(
        auctionId: auctionId,
        pageSize: pageSize,
        startAfter: startAfter,
      );
      return Right(result);
    } catch (e) {
      return Left(FailureMapper.fromException(e as Exception));
    }
  }

  @override
  Future<Either<Failure, BidEntity>> placeBid({
    required String auctionId,
    required String bidderId,
    required String? bidderName,
    required String? bidderPhotoURL,
    required double amount,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final placed = await bidRemoteDataSource.placeBidTransaction(
        auctionId: auctionId,
        bidderId: bidderId,
        bidderName: bidderName,
        bidderPhotoURL: bidderPhotoURL,
        amount: amount,
      );
      return Right(placed);
    } catch (e) {
      return Left(FailureMapper.fromException(e as Exception));
    }
  }

  @override
  Future<Either<Failure, BidEntity?>> getHighestBid(
      String auctionId) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final bid = await bidRemoteDataSource.getHighestBid(auctionId);
      return Right(bid);
    } catch (e) {
      return Left(FailureMapper.fromException(e as Exception));
    }
  }

  @override
  Stream<List<BidEntity>> streamBidsByAuction(String auctionId) {
    return bidRemoteDataSource.streamBidsByAuction(auctionId);
  }

  @override
  Future<Either<Failure, List<BidEntity>>> getBidsByUser(String userId) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final bids = await bidRemoteDataSource.getBidsByUser(userId);
      return Right(bids);
    } catch (e) {
      return Left(FailureMapper.fromException(e as Exception));
    }
  }
}
