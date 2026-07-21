import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../entities/auction_entity.dart';
import '../../repositories/auction_repository.dart';
import '../../../core/errors/failures/failure.dart';

class GetAuctionDetailsUseCase {
  final AuctionRepository repository;

  GetAuctionDetailsUseCase(this.repository);

  Future<Either<Failure, AuctionEntity>> call(AuctionDetailsParams params) {
    return repository.getAuctionById(params.auctionId);
  }
}

class AuctionDetailsParams extends Equatable {
  final String auctionId;

  const AuctionDetailsParams({required this.auctionId});

  @override
  List<Object> get props => [auctionId];
}
