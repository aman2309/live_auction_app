import 'package:dartz/dartz.dart';
import '../../entities/winner_entity.dart';
import '../../repositories/winner_repository.dart';
import '../../../core/errors/failures/failure.dart';

class GetWinnerByAuctionUseCase {
  final WinnerRepository repository;

  GetWinnerByAuctionUseCase(this.repository);

  Future<Either<Failure, WinnerEntity?>> call(String auctionId) {
    return repository.getWinnerByAuction(auctionId);
  }
}
