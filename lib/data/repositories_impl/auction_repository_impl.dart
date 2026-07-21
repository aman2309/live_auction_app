import 'package:dartz/dartz.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/auction_entity.dart';
import '../../domain/entities/paginated_auctions_result.dart';
import '../../domain/repositories/auction_repository.dart';
import '../datasources/remote/auction_remote_datasource.dart';
import '../models/auction_model.dart';
import '../../core/errors/failures/failure.dart';
import '../../core/errors/failures/failure_mapper.dart';
import '../../core/network/network_info.dart';

class AuctionRepositoryImpl implements AuctionRepository {
  final AuctionRemoteDataSource auctionRemoteDataSource;
  final NetworkInfo networkInfo;

  AuctionRepositoryImpl({
    required this.auctionRemoteDataSource,
    required this.networkInfo,
  });

  @override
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
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final result = await auctionRemoteDataSource.getAuctions(
        status: status,
        limit: limit,
        orderBy: orderBy,
        descending: descending,
        startAfter: startAfter,
        titleQuery: titleQuery,
        category: category,
        minPrice: minPrice,
        maxPrice: maxPrice,
      );
      return Right(result);
    } catch (e) {
      return Left(FailureMapper.fromException(e as Exception));
    }
  }

  @override
  Future<Either<Failure, AuctionEntity>> getAuctionById(String id) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final auction = await auctionRemoteDataSource.getAuctionById(id);
      return Right(auction);
    } catch (e) {
      return Left(FailureMapper.fromException(e as Exception));
    }
  }

  @override
  Future<Either<Failure, AuctionEntity>> createAuction(
      AuctionEntity auction) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final model = AuctionModel(
        id: '',
        title: auction.title,
        description: auction.description,
        images: auction.images,
        category: auction.category,
        startingPrice: auction.startingPrice,
        currentPrice: auction.currentPrice,
        minimumIncrement: auction.minimumIncrement,
        sellerId: auction.sellerId,
        sellerName: auction.sellerName,
        sellerPhotoURL: auction.sellerPhotoURL,
        status: auction.status,
        startTime: auction.startTime,
        endTime: auction.endTime,
        highestBidId: null,
        participantsCount: 0,
        bidsCount: 0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      final created = await auctionRemoteDataSource.createAuction(model);
      return Right(created);
    } catch (e) {
      return Left(FailureMapper.fromException(e as Exception));
    }
  }

  @override
  Future<Either<Failure, void>> updateAuction(AuctionEntity auction) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final model = AuctionModel(
        id: auction.id,
        title: auction.title,
        description: auction.description,
        images: auction.images,
        category: auction.category,
        startingPrice: auction.startingPrice,
        currentPrice: auction.currentPrice,
        minimumIncrement: auction.minimumIncrement,
        sellerId: auction.sellerId,
        sellerName: auction.sellerName,
        sellerPhotoURL: auction.sellerPhotoURL,
        status: auction.status,
        startTime: auction.startTime,
        endTime: auction.endTime,
        participantsCount: auction.participantsCount,
        bidsCount: auction.bidsCount,
        createdAt: auction.createdAt,
        updatedAt: DateTime.now(),
      );
      await auctionRemoteDataSource.updateAuction(model);
      return const Right(null);
    } catch (e) {
      return Left(FailureMapper.fromException(e as Exception));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAuction(String id) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      await auctionRemoteDataSource.deleteAuction(id);
      return const Right(null);
    } catch (e) {
      return Left(FailureMapper.fromException(e as Exception));
    }
  }

  @override
  Stream<List<AuctionEntity>> streamAuctions({
    String? status,
    String? category,
    double? minPrice,
    double? maxPrice,
    String? orderBy,
    bool descending = true,
    int? limit,
  }) {
    return auctionRemoteDataSource.streamAuctions(
      status: status,
      category: category,
      minPrice: minPrice,
      maxPrice: maxPrice,
      orderBy: orderBy,
      descending: descending,
      limit: limit,
    );
  }

  @override
  Stream<AuctionEntity> streamAuction(String id) {
    return auctionRemoteDataSource.streamAuction(id);
  }
}
