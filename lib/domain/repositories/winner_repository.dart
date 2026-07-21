import 'package:dartz/dartz.dart';
import '../entities/winner_entity.dart';
import '../../core/errors/failures/failure.dart';

abstract class WinnerRepository {
  Future<Either<Failure, WinnerEntity?>> getWinnerByAuction(String auctionId);
  Stream<WinnerEntity?> streamWinnerByAuction(String auctionId);
  Future<Either<Failure, List<WinnerEntity>>> getWinnersByUser(String userId);
  Future<Either<Failure, List<WinnerEntity>>> getWinnersBySeller(String sellerId);
}
