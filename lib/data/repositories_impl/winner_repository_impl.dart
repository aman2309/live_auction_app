import 'package:dartz/dartz.dart';
import '../../domain/entities/winner_entity.dart';
import '../../domain/repositories/winner_repository.dart';
import '../datasources/remote/winner_remote_datasource.dart';
import '../../core/errors/failures/failure.dart';
import '../../core/errors/failures/failure_mapper.dart';
import '../../core/network/network_info.dart';

class WinnerRepositoryImpl implements WinnerRepository {
  final WinnerRemoteDataSource winnerRemoteDataSource;
  final NetworkInfo networkInfo;

  WinnerRepositoryImpl({
    required this.winnerRemoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, WinnerEntity?>> getWinnerByAuction(
      String auctionId) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final winner = await winnerRemoteDataSource.getWinnerByAuction(auctionId);
      return Right(winner);
    } catch (e) {
      return Left(FailureMapper.fromException(e as Exception));
    }
  }

  @override
  Stream<WinnerEntity?> streamWinnerByAuction(String auctionId) {
    return winnerRemoteDataSource.streamWinnerByAuction(auctionId);
  }

  @override
  Future<Either<Failure, List<WinnerEntity>>> getWinnersByUser(
      String userId) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final winners = await winnerRemoteDataSource.getWinnersByUser(userId);
      return Right(winners);
    } catch (e) {
      return Left(FailureMapper.fromException(e as Exception));
    }
  }

  @override
  Future<Either<Failure, List<WinnerEntity>>> getWinnersBySeller(
      String sellerId) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final winners = await winnerRemoteDataSource.getWinnersBySeller(sellerId);
      return Right(winners);
    } catch (e) {
      return Left(FailureMapper.fromException(e as Exception));
    }
  }
}
